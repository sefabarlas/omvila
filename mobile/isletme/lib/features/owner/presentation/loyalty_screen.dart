import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/owner/data/loyalty_repository.dart';
import 'package:omvila_isletme/features/setup/data/services_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_sheets.dart'
    show PickRow;
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/image_upload.dart'
    show staleRecordMessage;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Önizlemede hedefe kalan randevu (panelle aynı: "3 randevu sonra Fön").
const _previewRemaining = 3;

/// Sadakat kartı (Sadakat, C6): kural marka geneli; kaydedince toplanan
/// damgalar ve haklar korunur (sunucu). OMVILA ilerleme için bildirim
/// göndermez.
class LoyaltyScreen extends ConsumerWidget {
  /// Sadakat kartı.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(loyaltyProgramProvider);
    final program = async.value;
    if (program != null) {
      return _LoyaltyForm(key: ValueKey(program.version), program: program);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
          children: [
            const ScreenTitle(title: 'Sadakat kartı', showBack: true),
            if (async.hasError)
              LoadError(
                title: 'Sadakat kartı yüklenemedi',
                error: async.error,
                icon: LucideIcons.coins,
                onRetry: () => ref.invalidate(loyaltyProgramProvider),
              )
            else
              const Loading(),
          ],
        ),
      ),
    );
  }
}

class _LoyaltyForm extends ConsumerStatefulWidget {
  const new({required this.program, super.key});

  final LoyaltyProgram program;

  @override
  ConsumerState<_LoyaltyForm> createState() => _LoyaltyFormState();
}

class _LoyaltyFormState extends ConsumerState<_LoyaltyForm> {
  late LoyaltyProgram p = widget.program;
  late LoyaltyDraft d = loyaltyDraft(p);
  late final _target = TextEditingController(text: d.stampTarget);
  LoyaltyErrors _errors = (
    stampTarget: null,
    rewardServiceId: null,
    eligibleServiceIds: null,
  );
  bool _saving = false;

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  void _set(LoyaltyDraft next) => setState(() => d = next);

  List<Service> get _services => [
    for (final s
        in ref.watch(catalogServicesProvider).value?.services ??
            const <Service>[])
      if (s.isActive) s,
  ];

  String? _rewardName(List<Service> services) {
    final id = d.rewardServiceId;
    if (id == null) {
      return null;
    }

    for (final s in services) {
      if (s.id == id) {
        return s.name;
      }
    }

    // Kayıtlı hediye hizmet pasifleşse de adıyla görünür.
    return p.rewardService?.id == id ? p.rewardService?.name : null;
  }

  Future<void> _pickReward(List<Service> services) async {
    final v = await pickChoice<String>(
      context,
      title: 'Hediye hizmet',
      choices: [for (final s in services) (value: s.id, label: s.name)],
      selected: d.rewardServiceId ?? '',
    );
    if (v != null && mounted) {
      _set((
        isEnabled: d.isEnabled,
        stampTarget: d.stampTarget,
        rewardServiceId: v,
        scope: d.scope,
        eligibleServiceIds: d.eligibleServiceIds,
        validityDays: d.validityDays,
      ));
    }
  }

  Future<void> _pickValidity() async {
    // Seçim sayfası null'ı "vazgeçti" sayar; Süresiz 0 ile taşınır.
    final v = await pickChoice<int>(
      context,
      title: 'Hediyenin geçerliliği',
      choices: [
        for (final days in loyaltyValidityDays)
          (value: days ?? 0, label: validityLabel(days)),
      ],
      selected: d.validityDays ?? 0,
    );
    if (v != null && mounted) {
      _set((
        isEnabled: d.isEnabled,
        stampTarget: d.stampTarget,
        rewardServiceId: d.rewardServiceId,
        scope: d.scope,
        eligibleServiceIds: d.eligibleServiceIds,
        validityDays: v == 0 ? null : v,
      ));
    }
  }

  void _toggleService(String id, {required bool on}) => _set((
    isEnabled: d.isEnabled,
    stampTarget: d.stampTarget,
    rewardServiceId: d.rewardServiceId,
    scope: d.scope,
    eligibleServiceIds: on
        ? [...d.eligibleServiceIds, id]
        : [
            for (final s in d.eligibleServiceIds)
              if (s != id) s,
          ],
    validityDays: d.validityDays,
  ));

  Future<void> _save() async {
    final errors = validateLoyalty(d, p);
    setState(() => _errors = errors);
    if (hasLoyaltyErrors(errors)) {
      return;
    }

    setState(() => _saving = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(saveLoyaltyProvider)(p.version, loyaltyUpdate(d));
      router.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Değişiklikler kaydedildi')),
      );
    } on ApiProblem catch (e) {
      final fields = e.errors.keys;
      if (e.status == 400 && fields.isNotEmpty) {
        setState(
          () => _errors = (
            stampTarget: fields.contains('stampTarget')
                ? 'Hedefi kontrol edin.'
                : null,
            rewardServiceId: fields.contains('rewardServiceId')
                ? 'Hediye hizmeti seçin: markanın etkin hizmetlerinden '
                      'biri olmalı.'
                : null,
            eligibleServiceIds: fields.contains('eligibleServiceIds')
                ? 'Damga veren hizmetleri kontrol edin.'
                : null,
          ),
        );
      } else {
        if (e.status == 412) {
          ref.invalidate(loyaltyProgramProvider);
        }

        messenger.showSnackBar(
          SnackBar(
            content: Text(
              e.status == 412 ? staleRecordMessage : errorMessage(e.code),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final services = _services;
    final reward = _rewardName(services);
    final brand = ref.watch(authControllerProvider).value?.brand.name ?? '';
    final parsed = int.tryParse(d.stampTarget);
    final target =
        parsed != null &&
            parsed >= p.stampTargetMin &&
            parsed <= p.stampTargetMax
        ? parsed
        : p.stampTarget;
    final note = OmvilaYazi.aciklama.copyWith(color: r.metinIkincil);
    final error = OmvilaYazi.aciklama.copyWith(color: r.hata);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            const ScreenTitle(title: 'Sadakat kartı', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Bütün şubelerde geçerli.',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            RowsCard(
              rows: [
                SwitchRow(
                  title: 'Sadakat kartı',
                  subtitle:
                      'Müşteri her tamamlanan randevuda bir damga alır; '
                      'hedefe ulaşınca seçtiğiniz hizmet bir kez hediye '
                      'olur.',
                  value: d.isEnabled,
                  onChanged: (v) => _set((
                    isEnabled: v,
                    stampTarget: d.stampTarget,
                    rewardServiceId: d.rewardServiceId,
                    scope: d.scope,
                    eligibleServiceIds: d.eligibleServiceIds,
                    validityDays: d.validityDays,
                  )),
                ),
                Padding(
                  padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
                  child: LabeledField(
                    label: 'Hedef',
                    child: TextField(
                      controller: _target,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        suffixText: 'randevu',
                        helperText:
                            'Kaç tamamlanan randevuda bir hediye kazanılır',
                        helperMaxLines: 2,
                        errorText: _errors.stampTarget,
                        errorMaxLines: 2,
                      ),
                      onChanged: (v) => _set((
                        isEnabled: d.isEnabled,
                        stampTarget: v,
                        rewardServiceId: d.rewardServiceId,
                        scope: d.scope,
                        eligibleServiceIds: d.eligibleServiceIds,
                        validityDays: d.validityDays,
                      )),
                    ),
                  ),
                ),
                PickRow(
                  title: 'Hediye hizmet',
                  subtitle:
                      _errors.rewardServiceId ??
                      'Hediye hakkı kasada bu hizmetin kalemine uygulanır; '
                          'kalem 0 ₺ olur',
                  value: reward ?? 'Seçin',
                  onTap: () => _pickReward(services),
                ),
                Padding(
                  padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: OmvilaBosluk.bosluk2,
                    children: [
                      Text(
                        'Damga veren hizmetler',
                        style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                      ),
                      OmvilaSegment<LoyaltyEligibleScope>(
                        ogeler: const [
                          OmvilaSegmentOgesi(
                            LoyaltyEligibleScope.allServices,
                            'Tüm hizmetler',
                          ),
                          OmvilaSegmentOgesi(
                            LoyaltyEligibleScope.selectedServices,
                            'Seçili hizmetler',
                          ),
                        ],
                        secili: d.scope,
                        onSecildi: (v) => _set((
                          isEnabled: d.isEnabled,
                          stampTarget: d.stampTarget,
                          rewardServiceId: d.rewardServiceId,
                          scope: v,
                          eligibleServiceIds: d.eligibleServiceIds,
                          validityDays: d.validityDays,
                        )),
                      ),
                      if (d.scope == LoyaltyEligibleScope.selectedServices) ...[
                        for (final s in services)
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            controlAffinity: ListTileControlAffinity.leading,
                            title: Text(s.name),
                            value: d.eligibleServiceIds.contains(s.id),
                            onChanged: (v) =>
                                _toggleService(s.id, on: v ?? false),
                          ),
                        if (_errors.eligibleServiceIds case final e?)
                          Text(e, style: error),
                      ],
                    ],
                  ),
                ),
                PickRow(
                  title: 'Hediyenin geçerliliği',
                  subtitle:
                      'Süre seçerseniz kullanılmayan hak bu sürenin '
                      'sonunda düşer',
                  value: validityLabel(d.validityDays),
                  onTap: _pickValidity,
                ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Müşteri nasıl görür'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            _Preview(
              title: '$brand sadakat kartı',
              target: target,
              reward: reward,
            ),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            Text(
              'Rezervasyon sayfasında ve OMVILA uygulamasında görünür. '
              'OMVILA ilerleme için SMS veya bildirim göndermez. Kuralı '
              'değiştirir veya kapatırsanız toplanan damgalar korunur.',
              style: note,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk4,
          ),
          child: OmvilaButon(
            etiket: 'Değişiklikleri kaydet',
            ikon: LucideIcons.check,
            tamGenislik: true,
            yukleniyor: _saving,
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
    );
  }
}

/// "Müşteri nasıl görür" önizlemesi: hedefe 3 kala kart.
class _Preview extends StatelessWidget {
  const new({required this.title, required this.target, this.reward});

  final String title;
  final int target;
  final String? reward;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final count = (target - _previewRemaining).clamp(0, target);
    final left = target - count;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
              ),
              Text(
                '$count/$target',
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
            ],
          ),
          ExcludeSemantics(
            child: Wrap(
              spacing: OmvilaBosluk.bosluk1,
              runSpacing: OmvilaBosluk.bosluk1,
              children: [
                for (var i = 0; i < target; i++)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i < count ? r.metinMarka : null,
                      border: i < count
                          ? null
                          : Border.all(color: r.cizgiGuclu, width: 1.5),
                    ),
                    child: i < count
                        ? Icon(LucideIcons.check, size: 14, color: r.zemin)
                        : i == target - 1
                        ? Icon(
                            LucideIcons.sparkles,
                            size: 14,
                            color: r.metinIkincil,
                          )
                        : null,
                  ),
              ],
            ),
          ),
          Text(
            reward == null
                ? '$left randevu sonra hediye'
                : '$left randevu sonra $reward hediye',
            style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
          ),
        ],
      ),
    );
  }
}

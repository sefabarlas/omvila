import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/setup/data/service_form.dart';
import 'package:omvila_isletme/features/setup/data/services_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/service_dialogs.dart';
import 'package:omvila_isletme/features/setup/presentation/stage_sheet.dart';
import 'package:omvila_isletme/shared/image_upload.dart'
    show staleRecordMessage;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "2 saat", "90 dk" (havale süresi).
String transferWindowLabel(int minutes) =>
    minutes % 60 == 0 ? '${minutes ~/ 60} saat' : '$minutes dk';

/// Hizmet ekle ve düzenle (HizmetEkle, HizmetEkleAsama, HizmetEkleKapora).
/// [serviceId] null ise yeni hizmet.
class ServiceEditScreen extends ConsumerWidget {
  /// Hizmet formu.
  const new({this.serviceId, super.key});

  /// Düzenlenen hizmet.
  final String? serviceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(serviceFormProvider(serviceId));
    final data = async.value;
    if (data != null) {
      return _ServiceForm(data: data, editing: serviceId != null);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
          children: [
            CloseTitle(serviceId == null ? 'Hizmet ekle' : 'Hizmeti düzenle'),
            if (async.hasError)
              LoadError(
                title: 'Hizmet yüklenemedi',
                error: async.error,
                icon: LucideIcons.tag,
                onRetry: () => ref.invalidate(serviceFormProvider(serviceId)),
              )
            else
              const Loading(),
          ],
        ),
      ),
    );
  }
}

class _ServiceForm extends ConsumerStatefulWidget {
  const new({required this.data, required this.editing});

  final ServiceFormData data;
  final bool editing;

  @override
  ConsumerState<_ServiceForm> createState() => _FormState();
}

class _FormState extends ConsumerState<_ServiceForm> {
  final String _idempotencyKey = newIdempotencyKey();
  late final ServiceDraft _draft = widget.data.resolved == null
      ? ServiceDraft.empty(
          categoryId: widget.data.categories.firstOrNull?.id,
          staffIds: [for (final s in widget.data.staff) s.id],
        )
      : ServiceDraft.of(widget.data.resolved!);
  late final _name = TextEditingController(text: _draft.name);
  late final _duration = TextEditingController(text: _draft.duration);
  late final _price = TextEditingController(text: _draft.price);
  late final _description = TextEditingController(text: _draft.description);
  late final _deposit = TextEditingController(text: _draft.depositValue);
  Map<ServiceField, String> _errors = const {};
  String? _nameTaken;
  bool _submitted = false;
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _duration, _price, _description, _deposit]) {
      c.dispose();
    }

    super.dispose();
  }

  bool get _depositOn => widget.data.depositAvailable;

  void _sync() {
    _draft
      ..name = _name.text
      ..duration = _duration.text
      ..price = _price.text
      ..description = _description.text
      ..depositValue = _deposit.text;
    if (_submitted) {
      _errors = _draft.validate(depositOn: _depositOn);
    }
  }

  void _update(VoidCallback change) => setState(() {
    change();
    _sync();
  });

  Future<void> _editStage([int? index]) async {
    final stage = await showOmvilaSheet<ServiceStage>(
      context,
      builder: (_) =>
          StageSheet(initial: index == null ? null : _draft.stages[index]),
    );
    if (stage == null || !mounted) {
      return;
    }

    final stages = [..._draft.stages];
    if (index == null) {
      stages.add(stage);
    } else {
      stages[index] = stage;
    }

    _setStages(stages);
  }

  /// Süre boşsa veya eski toplama eşitse yeni toplamla güncellenir.
  void _setStages(List<ServiceStage> stages) => _update(() {
    final previous = _draft.stageTotal;
    final duration = int.tryParse(_duration.text.trim());
    _draft.stages = stages;
    if (stages.isNotEmpty && (duration == null || duration == previous)) {
      _duration.text = '${_draft.stageTotal}';
    }
  });

  Future<void> _submit() async {
    _sync();
    final errors = _draft.validate(depositOn: _depositOn);
    setState(() {
      _submitted = true;
      _errors = errors;
      _nameTaken = null;
    });
    if (errors.isNotEmpty) {
      return;
    }

    setState(() => _saving = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(catalogActionsProvider)
          .saveService(widget.data, _draft, _idempotencyKey);
      router.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            widget.editing ? 'Hizmet kaydedildi' : 'Hizmet eklendi',
          ),
        ),
      );
    } on ApiProblem catch (e) {
      final taken = e.status == 409 && e.code != 'deposit_unavailable_no_iban';
      if (mounted && taken) {
        setState(() => _nameTaken = 'Bu adda bir hizmet zaten var.');
        return;
      }

      if (e.status == 412) {
        ref.invalidate(serviceFormProvider(widget.data.base?.id));
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.status == 412 ? staleRecordMessage : errorMessage(e.code),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _deactivate(Service service) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => DeactivateServiceDialog(serviceName: service.name),
    );
    if (ok != true || !mounted) {
      return;
    }

    setState(() => _saving = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(catalogActionsProvider)
          .setServiceActive(service.id, active: false);
      router.pop();
      messenger.showSnackBar(
        SnackBar(content: Text('${service.name} pasifleştirildi')),
      );
    } on ApiProblem catch (e) {
      if (e.code == 'service_in_use' && mounted) {
        setState(() => _saving = false);
        await showDialog<void>(
          context: context,
          builder: (_) => ServiceInUseDialog(
            serviceName: service.name,
            rows: serviceUsageRows(e.meta, service.name),
          ),
        );
        return;
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.status == 412 ? staleRecordMessage : errorMessage(e.code),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final data = widget.data;
    Text hint(String text) =>
        Text(text, style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil));

    final price = parseMoneyInput(_price.text.trim());
    final example = price == null || price == 0 ? null : formatMoney(price);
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
            CloseTitle(widget.editing ? 'Hizmeti düzenle' : 'Hizmet ekle'),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            LabeledField(
              label: 'Hizmet adı',
              child: TextField(
                controller: _name,
                maxLength: 120,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => _update(() => _nameTaken = null),
                decoration: InputDecoration(
                  counterText: '',
                  errorText: _nameTaken ?? _errors[ServiceField.name],
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            const SectionLabel('Kategori'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Wrap(
              spacing: OmvilaBosluk.bosluk2,
              runSpacing: OmvilaBosluk.bosluk2,
              children: [
                for (final c in data.categories)
                  SelectChip(
                    label: c.name,
                    selected: _draft.categoryId == c.id,
                    onTap: () => _update(() => _draft.categoryId = c.id),
                  ),
              ],
            ),
            if (_errors[ServiceField.category] case final error?)
              Padding(
                padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk1),
                child: Text(
                  error,
                  style: OmvilaYazi.aciklama.copyWith(color: r.hata),
                ),
              ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: OmvilaBosluk.bosluk3,
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Süre',
                    child: TextField(
                      controller: _duration,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _update(() {}),
                      decoration: InputDecoration(
                        suffixText: 'dk',
                        errorText: _errors[ServiceField.duration],
                        errorMaxLines: 3,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: LabeledField(
                    label: 'Fiyat',
                    child: TextField(
                      controller: _price,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      onChanged: (_) => _update(() {}),
                      decoration: moneyDecoration(
                        context,
                        helperText: '${data.branchName} şubesi',
                        errorText: _errors[ServiceField.price],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            const SectionLabel('Fiyat gösterimi'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            OmvilaSegment<ServicePriceDisplayEnum>(
              ogeler: const [
                OmvilaSegmentOgesi(ServicePriceDisplayEnum.fixed, 'Sabit'),
                OmvilaSegmentOgesi(
                  ServicePriceDisplayEnum.startingFrom,
                  'En az',
                ),
              ],
              secili: _draft.priceDisplay,
              onSecildi: (v) => _update(() => _draft.priceDisplay = v),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            hint(
              _draft.priceDisplay == ServicePriceDisplayEnum.startingFrom
                  ? 'En az: sayfada "${example ?? '450 ₺'}\'den" yazar.'
                  : 'Sabit: sayfada "${example ?? '450 ₺'}" yazar.',
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            LabeledField(
              label: 'Açıklama (isteğe bağlı)',
              child: TextField(
                controller: _description,
                maxLength: 1000,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => _update(() {}),
                decoration: const InputDecoration(counterText: ''),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            const SectionLabel('Kimler veriyor?'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            if (data.staff.isEmpty)
              hint('Personel ekleyince burada seçersiniz.')
            else
              Wrap(
                spacing: OmvilaBosluk.bosluk2,
                runSpacing: OmvilaBosluk.bosluk2,
                children: [
                  for (final s in data.staff)
                    SelectChip(
                      label: s.displayName ?? s.fullName,
                      selected: _draft.staffIds.contains(s.id),
                      onTap: () => _update(
                        () => _draft.staffIds.contains(s.id)
                            ? _draft.staffIds.remove(s.id)
                            : _draft.staffIds.add(s.id),
                      ),
                    ),
                ],
              ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            const SectionLabel('Aşamalar'),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            hint('Bekleme aşamasında personel başka müşteriye müsait görünür.'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            _stages(context),
            if (_draft.stages.isNotEmpty) ...[
              const SizedBox(height: OmvilaBosluk.bosluk2),
              hint(
                'Aşamalar toplamı ${formatDuration(_draft.stageTotal)}. '
                'Süre bu toplamla aynı olmalı.',
              ),
            ],
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Kapora'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            _depositCard(context),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Rezervasyon'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            SurfaceCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                title: Text(
                  'Online randevuya açık',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                subtitle: hint('Rezervasyon sayfasında görünür'),
                value: _draft.isOnlineBookable,
                thumbIcon: switchThumbIcon,
                onChanged: (v) => _update(() => _draft.isOnlineBookable = v),
              ),
            ),
            if (data.base case final base? when base.isActive) ...[
              const SizedBox(height: OmvilaBosluk.bosluk5),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: r.hata),
                onPressed: _saving ? null : () => _deactivate(base),
                icon: const Icon(LucideIcons.ban, size: 20),
                label: const Text('Hizmeti pasifleştir'),
              ),
            ],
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
            etiket: widget.editing ? 'Kaydet' : 'Hizmeti ekle',
            tamGenislik: true,
            yukleniyor: _saving,
            onPressed: _saving ? null : _submit,
          ),
        ),
      ),
    );
  }

  Widget _stages(BuildContext context) {
    final r = context.omvilaRenkler;
    final stages = _draft.stages;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (i, s) in stages.indexed) ...[
            if (i > 0) Divider(height: 1, color: r.cizgi),
            PopupMenuButton<bool>(
              tooltip: '${s.name} aşaması',
              onSelected: (edit) =>
                  edit ? _editStage(i) : _setStages([...stages]..removeAt(i)),
              itemBuilder: (_) => const [
                PopupMenuItem(value: true, child: Text('Aşamayı düzenle')),
                PopupMenuItem(value: false, child: Text('Aşamayı kaldır')),
              ],
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: OmvilaBosluk.bosluk4,
                  vertical: OmvilaBosluk.bosluk3,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            style: OmvilaYazi.govdeGuclu.copyWith(
                              color: r.metin,
                            ),
                          ),
                          if (!s.staffBusy)
                            Text(
                              'Personel boşta',
                              style: OmvilaYazi.aciklama.copyWith(
                                color: r.metinIkincil,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Text(
                      formatDuration(s.durationMinutes),
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (stages.length < maxStages) ...[
            if (stages.isNotEmpty) Divider(height: 1, color: r.cizgi),
            ListTile(
              leading: Icon(LucideIcons.plus, color: r.metinMarka),
              title: Text(
                'Aşama ekle',
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metinMarka),
              ),
              onTap: _editStage,
            ),
          ],
        ],
      ),
    );
  }

  Widget _depositCard(BuildContext context) {
    final r = context.omvilaRenkler;
    final window = widget.data.transferWindowMinutes;
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk4,
        vertical: OmvilaBosluk.bosluk3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Kapora',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  !_depositOn
                      ? "IBAN yok · Menü › Kapora ve IBAN'dan ekleyin"
                      : window == null
                      ? 'IBAN tanımlı'
                      : 'IBAN tanımlı · havale süresi '
                            '${transferWindowLabel(window)}',
                  style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          Text(
            _depositOn ? depositModeLabel(_draft.depositMode) : 'Yok',
            style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
          ),
          if (_depositOn)
            Icon(LucideIcons.chevronRight, size: 20, color: r.metinIkincil),
        ],
      ),
    );
    final always =
        _depositOn && _draft.depositMode == DepositRuleModeEnum.always;
    final percent = _draft.depositKind == DepositKind.percent;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_depositOn)
            PopupMenuButton<DepositRuleModeEnum>(
              tooltip: 'Kapora',
              onSelected: (mode) => _update(() => _draft.depositMode = mode),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: DepositRuleModeEnum.inherit,
                  child: Text('Genel ayara uy'),
                ),
                PopupMenuItem(
                  value: DepositRuleModeEnum.always,
                  child: Text('Her zaman iste'),
                ),
                PopupMenuItem(
                  value: DepositRuleModeEnum.never,
                  child: Text('İsteme'),
                ),
              ],
              child: row,
            )
          else
            row,
          if (always)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                OmvilaBosluk.bosluk4,
                0,
                OmvilaBosluk.bosluk4,
                OmvilaBosluk.bosluk4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: OmvilaBosluk.bosluk3,
                children: [
                  OmvilaSegment<DepositKind>(
                    ogeler: const [
                      OmvilaSegmentOgesi(DepositKind.amount, 'Tutar'),
                      OmvilaSegmentOgesi(DepositKind.percent, 'Yüzde'),
                    ],
                    secili: _draft.depositKind,
                    onSecildi: (v) => _update(() {
                      _draft.depositKind = v;
                      _deposit.clear();
                    }),
                  ),
                  LabeledField(
                    label: percent ? 'Kapora oranı' : 'Kapora tutarı',
                    child: TextField(
                      controller: _deposit,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: !percent,
                      ),
                      onChanged: (_) => _update(() {}),
                      decoration: percent
                          ? InputDecoration(
                              prefixText: '% ',
                              errorText: _errors[ServiceField.deposit],
                            )
                          : moneyDecoration(
                              context,
                              errorText: _errors[ServiceField.deposit],
                            ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

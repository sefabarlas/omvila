import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/setup/data/rules_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/staff_sheets.dart'
    show PickRow;
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/image_upload.dart'
    show staleRecordMessage;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Yanıt süresi etiketi ("2 saat").
String durationLabel(int minutes) =>
    minutes < 60 ? '$minutes dakika' : '${minutes ~/ 60} saat';

/// İptal ve erteleme sınırı ("24 saat önce"; 0: "Sınır yok").
String cutoffLabel(int hours) => hours == 0 ? 'Sınır yok' : '$hours saat önce';

// Seçenekler sözleşmedeki aralıklardan, panelle aynı (sureler-ve-ayarlar.md).
const _approvalTimeouts = [30, 60, 120, 240];
const _cutoffHours = [0, 2, 4, 6, 12, 24, 48, 72];
const _noShowMinutes = [5, 10, 15, 20, 30, 45, 60];

/// Randevu kuralları (RandevuKurallari): onay, iptal, gelmedi, gizlilik;
/// bütün şubelerde ortak.
class BookingRulesScreen extends ConsumerWidget {
  /// Randevu kuralları.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(brandSettingsProvider);
    final settings = async.value;
    if (settings != null) {
      return _RulesForm(key: ValueKey(settings.version), settings: settings);
    }

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
          children: [
            const ScreenTitle(title: 'Randevu kuralları', showBack: true),
            if (async.hasError)
              LoadError(
                title: 'Kurallar yüklenemedi',
                error: async.error,
                icon: LucideIcons.calendarCheck,
                onRetry: () => ref.invalidate(brandSettingsProvider),
              )
            else
              const Loading(),
          ],
        ),
      ),
    );
  }
}

class _RulesForm extends ConsumerStatefulWidget {
  const new({required this.settings, super.key});

  final BrandSettings settings;

  @override
  ConsumerState<_RulesForm> createState() => _RulesFormState();
}

class _RulesFormState extends ConsumerState<_RulesForm> {
  late final BrandSettings s = widget.settings;
  late bool _approval = s.requiresApproval;
  late int _timeout = int.parse(s.approvalTimeoutMinutes.value);
  late bool _staffChoice = s.allowStaffSelection;
  late bool _anyStaff = s.allowAnyStaffOption;
  late int _cancel = s.cancellationCutoffHours;
  late int _reschedule = s.rescheduleCutoffHours;
  late int _noShow = s.noShowAfterMinutes;
  late bool _mask = s.maskCustomerPhoneFromStaff;
  bool _saving = false;

  Future<void> _pick(
    String title,
    List<Choice<int>> choices,
    int selected,
    void Function(int) set,
  ) async {
    final v = await pickChoice<int>(
      context,
      title: title,
      choices: choices,
      selected: selected,
    );
    if (v != null && mounted) {
      setState(() => set(v));
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(rulesActionsProvider).saveRules(s, (
        requiresApproval: _approval,
        approvalTimeoutMinutes: _timeout,
        allowStaffSelection: _staffChoice,
        allowAnyStaffOption: _anyStaff,
        cancellationCutoffHours: _cancel,
        rescheduleCutoffHours: _reschedule,
        noShowAfterMinutes: _noShow,
        maskCustomerPhoneFromStaff: _mask,
        depositPolicy: null,
        riskyCustomerNoShowThreshold: null,
      ));
      router.pop();
      messenger.showSnackBar(const SnackBar(content: Text('Kaydedildi')));
    } on ApiProblem catch (e) {
      if (e.status == 412) {
        ref.invalidate(brandSettingsProvider);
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
            const ScreenTitle(title: 'Randevu kuralları', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Bütün şubeler için ortak.',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            const SectionHeader('Online randevu'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            RowsCard(
              rows: [
                SwitchRow(
                  title: 'Randevular onayımla kesinleşsin',
                  subtitle:
                      'Açıksa online talepler "Onay bekliyor" olarak '
                      'düşer',
                  value: _approval,
                  onChanged: (v) => setState(() => _approval = v),
                ),
                if (_approval)
                  PickRow(
                    title: 'Yanıt süresi',
                    subtitle: 'Süre dolunca talep otomatik iptal edilir',
                    value: durationLabel(_timeout),
                    onTap: () => _pick(
                      'Yanıt süresi',
                      withCurrent(_approvalTimeouts, _timeout, durationLabel),
                      _timeout,
                      (v) => _timeout = v,
                    ),
                  ),
                SwitchRow(
                  title: 'Müşteri personel seçebilsin',
                  subtitle: 'Rezervasyon sayfasında personel adımı',
                  value: _staffChoice,
                  onChanged: (v) => setState(() => _staffChoice = v),
                ),
                if (_staffChoice)
                  SwitchRow(
                    title: '"Fark etmez" seçeneği',
                    subtitle: 'En erken uygun personel atanır',
                    value: _anyStaff,
                    onChanged: (v) => setState(() => _anyStaff = v),
                  ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('İptal ve gelmeme'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            RowsCard(
              rows: [
                PickRow(
                  title: 'Ücretsiz iptal',
                  subtitle: 'Bu süreden sonra müşteri salonu arar',
                  value: cutoffLabel(_cancel),
                  onTap: () => _pick(
                    'Ücretsiz iptal',
                    withCurrent(_cutoffHours, _cancel, cutoffLabel),
                    _cancel,
                    (v) => _cancel = v,
                  ),
                ),
                PickRow(
                  title: 'Erteleme',
                  subtitle: 'Bu süreden az kala saat değişmez',
                  value: cutoffLabel(_reschedule),
                  onTap: () => _pick(
                    'Erteleme',
                    withCurrent(_cutoffHours, _reschedule, cutoffLabel),
                    _reschedule,
                    (v) => _reschedule = v,
                  ),
                ),
                PickRow(
                  title: '"Gelmedi" sayılma',
                  subtitle: 'Randevudan bu kadar sonra Geldi yoksa',
                  value: '$_noShow dakika',
                  onTap: () => _pick(
                    '"Gelmedi" sayılma',
                    withCurrent(_noShowMinutes, _noShow, (n) => '$n dakika'),
                    _noShow,
                    (v) => _noShow = v,
                  ),
                ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk6),
            const SectionHeader('Gizlilik'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            RowsCard(
              rows: [
                SwitchRow(
                  title: 'Telefonu personelden gizle',
                  subtitle:
                      'Personel numarayı maskeli görür; Ara butonu '
                      'yine çalışır',
                  value: _mask,
                  onChanged: (v) => setState(() => _mask = v),
                ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            Text(
              'Personele ek yetkiler (kendi randevusunu iptal, kapora '
              'işaretleme) salon panelinde Roller ve yetkiler’de.',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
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
            etiket: 'Kaydet',
            tamGenislik: true,
            yukleniyor: _saving,
            onPressed: _saving ? null : _save,
          ),
        ),
      ),
    );
  }
}

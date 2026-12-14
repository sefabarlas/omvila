import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/owner/data/owner_settings_repository.dart';
import 'package:omvila_isletme/features/owner/presentation/owner_scaffold.dart';
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Müşteri bildirimleri (BildirimAyarlariMarka; settings.manage):
/// hatırlatma zamanları, değerlendirme daveti, haftalık özet e-postası,
/// şablon listesi. Şablon metni panelde düzenlenir; uygulama göndermez.
class CustomerNotificationsScreen extends StatelessWidget {
  /// Ekran.
  const new({super.key});

  @override
  Widget build(BuildContext context) => OwnerLoader<NotificationSettings>(
    title: 'Bildirimler ve SMS',
    provider: notificationSettingsProvider,
    errorTitle: 'Bildirim ayarları yüklenemedi',
    icon: LucideIcons.bellRing,
    form: (s) => _Form(key: ValueKey(s.version), settings: s),
  );
}

class _Form extends ConsumerStatefulWidget {
  const new({required this.settings, super.key});

  final NotificationSettings settings;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final NotificationSettings s = widget.settings;
  late List<int> _reminders = [...s.reminderOffsetsMinutes];
  late bool _review = s.reviewInviteEnabled;
  late bool _weekly = s.weeklySummaryEmailEnabled;
  bool _saving = false;

  Future<void> _add() async {
    final available = [
      for (final m in reminderChoices)
        if (!_reminders.contains(m)) m,
    ];
    final v = await pickChoice<int>(
      context,
      title: 'Hatırlatma zamanı',
      choices: [for (final m in available) (value: m, label: reminderLabel(m))],
      selected: -1,
    );
    if (v != null && mounted) {
      setState(() => _reminders = [..._reminders, v]..sort((a, b) => b - a));
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    await runOwnerSave(
      context,
      () => ref
          .read(ownerSettingsActionsProvider)
          .saveNotifications(
            s.version,
            reminders: _reminders,
            reviewInvite: _review,
            weeklySummary: _weekly,
          ),
      onStale: () => ref.invalidate(notificationSettingsProvider),
    );
    if (mounted) {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final channels = ref.watch(channelsProvider);
    final note = OmvilaYazi.aciklama.copyWith(color: r.metinIkincil);
    return OwnerForm(
      title: 'Bildirimler ve SMS',
      context_: 'Bütün şubeler için ortak',
      saving: _saving,
      onSave: _save,
      children: [
        const SectionHeader('Hatırlatmalar'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        RowsCard(
          rows: [
            Padding(
              padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: OmvilaBosluk.bosluk2,
                children: [
                  Text(
                    'Randevu hatırlatma zamanları',
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                  Text(
                    'Her hatırlatma ayrı mesajdır. Uygulama yüklüyse önce '
                    'bildirim gider, ulaşmazsa ${channels.names}.',
                    style: note,
                  ),
                  Wrap(
                    spacing: OmvilaBosluk.bosluk2,
                    runSpacing: OmvilaBosluk.bosluk2,
                    children: [
                      if (_reminders.isEmpty)
                        Text('Hatırlatma gönderilmez.', style: note),
                      for (final m in _reminders)
                        InputChip(
                          label: Text(reminderLabel(m)),
                          deleteButtonTooltipMessage:
                              '${reminderLabel(m)} hatırlatmasını kaldır',
                          onDeleted: () => setState(
                            () => _reminders = [
                              for (final x in _reminders)
                                if (x != m) x,
                            ],
                          ),
                        ),
                      if (_reminders.length < maxReminders)
                        ActionChip(
                          avatar: const Icon(LucideIcons.plus, size: 16),
                          label: const Text('Ekle'),
                          onPressed: _add,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (channels.smsEnabled)
              SwitchRow(
                title: 'Değerlendirme daveti',
                subtitle: 'Randevu tamamlandığında müşteriye gönderilir.',
                value: _review,
                onChanged: (v) => setState(() => _review = v),
              )
            else
              // Davet yalnız SMS ile gider; kayıtlı seçim değişmez.
              _InfoRow(
                title: 'Değerlendirme daveti',
                subtitle:
                    'Randevu tamamlandığında müşteriye gönderilir. SMS '
                    'açılana kadar gönderilmez.',
                trailing: const TagPill('Gönderilmiyor', tone: TagTone.notr),
                note: note,
              ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk6),
        const SectionHeader('İşletme e-postaları'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        RowsCard(
          rows: [
            SwitchRow(
              title: 'Haftalık özet e-postası',
              subtitle:
                  'Her pazartesi geçen haftanın özeti işletme e-postanıza '
                  'gider. Abonelik, havale ve kontör e-postaları '
                  'kapatılamaz.',
              value: _weekly,
              onChanged: (v) => setState(() => _weekly = v),
            ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk6),
        const SectionHeader('SMS şablonları'),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        if (s.templates.isEmpty)
          Text('Düzenlenebilen şablon yok.', style: note)
        else
          RowsCard(
            rows: [
              for (final t in s.templates)
                Padding(
                  padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: OmvilaBosluk.bosluk3,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              templateName(t),
                              style: OmvilaYazi.govdeGuclu.copyWith(
                                color: r.metin,
                              ),
                            ),
                            Text(
                              t.customBody ?? t.systemBody,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: note,
                            ),
                          ],
                        ),
                      ),
                      if (t.customBody != null)
                        const TagPill('Sizin metniniz', tone: TagTone.marka)
                      else
                        const TagPill('Sistem şablonu', tone: TagTone.notr),
                    ],
                  ),
                ),
            ],
          ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Text(
          channels.smsEnabled
              ? 'Şablon metinlerini salon panelinden düzenlersiniz.'
              : 'SMS açılınca kullanılır. Metinleri salon panelinden '
                    'düzenlersiniz.',
          style: note,
        ),
      ],
    );
  }
}

/// Anahtarı olmayan ayar satırı: başlık, açıklama ve sağda durum etiketi.
class _InfoRow extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.note,
  });

  final String title;
  final String subtitle;
  final Widget trailing;
  final TextStyle note;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: OmvilaBosluk.bosluk3,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: OmvilaYazi.govdeGuclu.copyWith(
                  color: context.omvilaRenkler.metin,
                ),
              ),
              Text(subtitle, style: note),
            ],
          ),
        ),
        trailing,
      ],
    ),
  );
}

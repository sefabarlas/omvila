import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/features/today/data/today_repository.dart';
import 'package:omvila_isletme/features/today/presentation/today_format.dart';
import 'package:omvila_ui/omvila_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Randevusuz gün (MainBos): "RANDEVU 0 · bugün" ve yanında "ÇALIŞMA 10–20 ·
/// bugün açık" (manageGetToday workingHours: personel kaydı varsa kişinin,
/// yoksa şubenin bugünkü saatleri). Saat yoksa "Kapalı · bugün"; sunucu alanı
/// hiç göndermezse çalışma bloğu çizilmez.
class TodayEmpty extends ConsumerWidget {
  /// Boş gün.
  const TodayEmpty({
    required this.canQueueWalkIn,
    required this.timeZone,
    this.workingHours,
    super.key,
  });

  /// walkin.manage.
  final bool canQueueWalkIn;

  /// Bugünkü çalışma aralıkları (UTC); null = sunucu göndermedi.
  final List<TodayWorkingInterval>? workingHours;

  /// Şubenin saat dilimi.
  final String timeZone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = ref.watch(bookingUrlProvider).value;
    final hours = workingHours;
    final hoursLabel = hours == null
        ? null
        : workingHoursLabel(hours, timeZone);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          spacing: OmvilaBosluk.bosluk3,
          children: [
            const Expanded(
              child: BentoBlok(
                ton: BentoTonu.kum,
                ustEtiket: 'Randevu',
                deger: '0',
                aciklama: 'bugün',
              ),
            ),
            if (hours == null)
              const Spacer()
            else
              Expanded(
                child: BentoBlok(
                  ton: BentoTonu.yuzey,
                  ustEtiket: 'Çalışma',
                  deger: hoursLabel ?? 'Kapalı',
                  aciklama: hoursLabel == null ? 'bugün' : 'bugün açık',
                ),
              ),
          ],
        ),
        const OmvilaBosDurum(
          ikon: LucideIcons.calendar,
          baslik: 'Bugün randevunuz yok',
          aciklama:
              'Yeni randevular burada sırayla görünür. Boş saatleri '
              'doldurmak için bağlantınızı paylaşabilirsiniz.',
        ),
        if (url != null) ...[
          ActionCard(
            emphasized: true,
            icon: LucideIcons.share2,
            title: 'Rezervasyon bağlantısını paylaş',
            subtitle: url.replaceFirst(RegExp('^https?://'), ''),
            onTap: () =>
                SharePlus.instance.share(ShareParams(uri: Uri.parse(url))),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk2),
        ],
        if (canQueueWalkIn)
          ActionCard(
            icon: LucideIcons.users,
            title: 'Kapıdan gelen müşteriyi sıraya al',
            subtitle: 'Randevusuz gelenler için',
            onTap: () => context.push(Routes.walkIns),
          ),
      ],
    );
  }
}

/// Boş ekrandaki eylem kartı (ikon kutusu, başlık, alt satır, ok).
class ActionCard extends StatelessWidget {
  /// Kart.
  const ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.emphasized = false,
    super.key,
  });

  /// İkon.
  final IconData icon;

  /// Başlık (fiille başlar).
  final String title;

  /// Alt satır.
  final String subtitle;

  /// Dokununca.
  final VoidCallback onTap;

  /// Petrol zeminli birincil kart.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final background = emphasized ? r.blokMarka : r.zeminYukseltilmis;
    final foreground = emphasized ? r.metinTers : r.metin;
    final secondary = emphasized ? r.metinTers : r.metinIkincil;
    final radius = BorderRadius.circular(OmvilaKose.koseXl);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: context.omvilaGolgeler.golgeSm,
      ),
      child: Material(
        color: background,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: emphasized
                        ? r.metinTers.withValues(alpha: 0.12)
                        : r.zeminIkincil,
                    borderRadius: BorderRadius.circular(OmvilaKose.koseSm),
                  ),
                  child: Icon(icon, size: 20, color: foreground),
                ),
                const SizedBox(width: OmvilaBosluk.bosluk3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        // Tasarımda ekstra kalın ve tek satır (MainBos):
                        // `bos-durum-basligi` gibi -0.02em harf aralığı.
                        style: OmvilaYazi.govdeGuclu.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w800,
                          letterSpacing:
                              OmvilaYazi.govdeGuclu.fontSize! * -0.02,
                        ),
                      ),
                      Text(
                        subtitle,
                        style: OmvilaYazi.ikincil.copyWith(color: secondary),
                      ),
                    ],
                  ),
                ),
                Icon(LucideIcons.chevronRight, size: 20, color: foreground),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

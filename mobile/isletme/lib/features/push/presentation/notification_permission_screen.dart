import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:omvila_isletme/features/push/data/push_prompt_controller.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/brand_backdrop.dart';
import 'package:omvila_isletme/shared/full_height_scroll.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Bildirim izni (BildirimIzni): sistem istemi yalnız "Bildirimlere izin
/// ver"e basınca açılır; "Şimdi değil" Bugün'de şerit bırakır. Onay süresi
/// ayardan gelir; metinde sabit süre yazılmaz (T-107).
class NotificationPermissionScreen extends ConsumerWidget {
  /// İzin ekranı.
  const NotificationPermissionScreen({super.key});

  Future<void> _answer(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    await action();
    if (context.mounted) {
      context.go(Routes.today);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final controller = ref.read(pushPromptProvider.notifier);
    return Scaffold(
      body: FullHeightScroll(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BrandBackdrop(
              layout: BrandBackdropLayout.permission,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(28),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    OmvilaBosluk.bosluk6,
                    OmvilaBosluk.bosluk12 + OmvilaBosluk.bosluk6,
                    OmvilaBosluk.bosluk6,
                    172,
                  ),
                  child: ExcludeSemantics(
                    child: Column(
                      children: [
                        _SampleNotification(
                          icon: LucideIcons.clock,
                          title: 'Onay bekliyor',
                          body: 'Selin A. · Yarın 11:00 boya',
                          time: 'şimdi',
                          background: r.zeminYukseltilmis,
                          foreground: r.metin,
                        ),
                        const SizedBox(height: OmvilaBosluk.bosluk2),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: OmvilaBosluk.bosluk4,
                          ),
                          child: _SampleNotification(
                            icon: LucideIcons.calendarPlus,
                            body: 'Yeni randevu: Derya Ş. · 13:00 kesim',
                            background: r.zeminYukseltilmis.withValues(
                              alpha: 0.8,
                            ),
                            foreground: r.metin,
                            compact: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(OmvilaBosluk.bosluk6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          'Talepleri anında görün',
                          style: OmvilaYazi.baslik1.copyWith(
                            color: r.metin,
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: OmvilaBosluk.bosluk3),
                      Text(
                        'Yeni randevu, onay bekleyen talep ve sıra '
                        'bildirimleri gelsin. Onay bekleyen bir talep '
                        'süresi içinde yanıtlanmazsa otomatik iptal olur.',
                        style: OmvilaYazi.ikincil.copyWith(
                          color: r.metinIkincil,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: OmvilaBosluk.bosluk6),
                      OmvilaButon(
                        etiket: 'Bildirimlere izin ver',
                        boyut: OmvilaButonBoyutu.lg,
                        tamGenislik: true,
                        onPressed: () => _answer(context, controller.request),
                      ),
                      const SizedBox(height: OmvilaBosluk.bosluk2),
                      OmvilaButon(
                        etiket: 'Şimdi değil',
                        tur: OmvilaButonTuru.hayalet,
                        boyut: OmvilaButonBoyutu.lg,
                        tamGenislik: true,
                        onPressed: () => _answer(context, controller.skip),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SampleNotification extends StatelessWidget {
  const _SampleNotification({
    required this.icon,
    required this.body,
    required this.background,
    required this.foreground,
    this.title,
    this.time,
    this.compact = false,
  });

  final IconData icon;
  final String? title;
  final String body;
  final String? time;
  final Color background;
  final Color foreground;

  /// İkinci (arkadaki) bildirim: küçük, nane tonlu ikon kutusu.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final heading = title;
    final stamp = time;
    final iconBox = compact ? 30.0 : 36.0;
    return Container(
      padding: EdgeInsets.all(
        compact ? OmvilaBosluk.bosluk3 + 2 : OmvilaBosluk.bosluk3,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
      ),
      child: Row(
        crossAxisAlignment: compact
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Container(
            width: iconBox,
            height: iconBox,
            decoration: BoxDecoration(
              color: compact ? r.marka.withValues(alpha: 0.3) : r.bilgiZemin,
              borderRadius: BorderRadius.circular(OmvilaKose.koseSm),
            ),
            child: Icon(
              icon,
              size: compact ? 16 : 20,
              color: compact ? r.metinMarka : r.bilgi,
            ),
          ),
          const SizedBox(width: OmvilaBosluk.bosluk3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (heading != null)
                  Text(
                    heading,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: foreground),
                  ),
                Text(
                  body,
                  style: (compact ? OmvilaYazi.aciklama : OmvilaYazi.ikincil)
                      .copyWith(color: foreground),
                ),
              ],
            ),
          ),
          if (stamp != null) ...[
            const SizedBox(width: OmvilaBosluk.bosluk2),
            Text(
              stamp,
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
            ),
          ],
        ],
      ),
    );
  }
}

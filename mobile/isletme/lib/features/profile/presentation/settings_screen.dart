import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/tema_tercihi_controller.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Ayarlar (Ayarlar): Profil'deki ayarlar ikonu açar. Bildirim ayarlarına
/// geçiş ve bu telefondaki tema tercihi (Açık / Koyu / Sistem).
class SettingsScreen extends ConsumerWidget {
  /// Ayarlar.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final tema =
        ref.watch(temaTercihiProvider).value ?? OmvilaTemaTercihi.sistem;
    return Scaffold(
      backgroundColor: r.zemin,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk8,
          ),
          children: [
            const ScreenTitle(title: 'Ayarlar', showBack: true),
            const SizedBox(height: OmvilaBosluk.bosluk1),
            Text(
              'Bu telefondaki uygulama ayarları.',
              style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            SurfaceCard(
              padding: const EdgeInsets.symmetric(
                vertical: OmvilaBosluk.bosluk1,
              ),
              child: InkWell(
                onTap: () => context.push(Routes.notificationSettings),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: OmvilaBosluk.bosluk4,
                    vertical: OmvilaBosluk.bosluk3,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: r.zeminIkincil,
                          borderRadius: BorderRadius.circular(
                            OmvilaKose.koseSm,
                          ),
                        ),
                        child: Icon(LucideIcons.bell, size: 18, color: r.metin),
                      ),
                      const SizedBox(width: OmvilaBosluk.bosluk3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Bildirim ayarları',
                              style: OmvilaYazi.govdeGuclu.copyWith(
                                color: r.metin,
                              ),
                            ),
                            Text(
                              'Telefonunuza gelen bildirimler',
                              style: OmvilaYazi.aciklama.copyWith(
                                color: r.metinIkincil,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(LucideIcons.chevronRight, size: 18, color: r.metin),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk5),
            const SectionHeader('Tema'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            SurfaceCard(
              child: OmvilaTemaSecici(
                secili: tema,
                onSecildi: (t) => ref.read(temaTercihiProvider.notifier).sec(t),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

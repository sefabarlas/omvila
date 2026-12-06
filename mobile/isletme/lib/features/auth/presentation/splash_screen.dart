import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/auth/presentation/splash_intro.dart';
import 'package:omvila_isletme/features/push/data/push_prompt_controller.dart';
import 'package:omvila_isletme/shared/brand_backdrop.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Açılış (Acilis): oturum okunurken. Bağlantı hatasında "Tekrar dene".
/// Sistem açılış ekranındaki amblem tasarımdaki yerine kayar, gerisi belirir
/// (omvila_ui `AcilisGirisi`).
class SplashScreen extends ConsumerWidget {
  /// Açılış.
  const SplashScreen({super.key});

  /// Amblem kenarı; sistem açılış ekranındaki amblemle aynı
  /// (design-tokens app-icons.ts `splashMark`).
  static const double _markSize = 58;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final error = ref.watch(authControllerProvider).error;
    final onBrand = r.metinTers;
    final mark = ref.watch(splashMarkProvider);
    return AcilisGirisi(
      onBitti: ref.read(splashIntroProvider.notifier).done,
      child: Scaffold(
        body: SizedBox.expand(
          child: BrandBackdrop(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(OmvilaBosluk.bosluk6),
                child: Column(
                  children: [
                    const Spacer(),
                    AcilisAmblemi(
                      child: mark == null
                          ? const AppIcon(size: _markSize)
                          : OnYukluCizim(
                              resim: mark.picture,
                              cizimBoyutu: mark.size,
                              boyut: _markSize,
                              etiket: 'OMVILA',
                            ),
                    ),
                    const SizedBox(height: OmvilaBosluk.bosluk3),
                    AcilisBelirme(
                      child: Column(
                        children: [
                          Text(
                            'OMVILA',
                            style: OmvilaYazi.baslik1.copyWith(
                              color: onBrand,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: OmvilaBosluk.bosluk2),
                          Text(
                            'İŞLETME',
                            style: OmvilaYazi.aciklama.copyWith(
                              color: onBrand.withValues(alpha: 0.8),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (error != null) ...[
                      Text(
                        errorMessage(
                          error is ApiProblem ? error.code : null,
                        ),
                        textAlign: TextAlign.center,
                        style: OmvilaYazi.ikincil.copyWith(color: onBrand),
                      ),
                      const SizedBox(height: OmvilaBosluk.bosluk3),
                      OmvilaButon(
                        etiket: 'Tekrar dene',
                        tur: OmvilaButonTuru.ikincil,
                        onPressed: () {
                          ref
                            ..invalidate(authControllerProvider)
                            ..invalidate(pushPromptProvider);
                        },
                      ),
                      const SizedBox(height: OmvilaBosluk.bosluk6),
                    ],
                    AcilisBelirme(
                      child: Text(
                        'İşim cebimde',
                        style: OmvilaYazi.ikincil.copyWith(
                          color: onBrand,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_musteri/features/auth/presentation/acilis_girisi.dart';
import 'package:omvila_musteri/shared/widgets/omvila_logo.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Açılış: cihazdaki oturum okunurken (Acilis.png). Petrol zemin iki temada
/// da aynıdır. Sistem açılış ekranındaki amblem tasarımdaki yerine kayar,
/// gerisi belirir (omvila_ui `AcilisGirisi`).
class AcilisEkrani extends ConsumerWidget {
  /// Ekran.
  const AcilisEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    return AcilisGirisi(
      onBitti: ref.read(acilisGirisiProvider.notifier).bitti,
      child: Scaffold(
        backgroundColor: r.blokMarka,
        body: Stack(
          children: [
            Positioned(
              top: 120,
              right: -60,
              child: DekorKare(
                renk: r.metinTers.withValues(alpha: 0.08),
                boyut: 220,
                aci: 0.26,
              ),
            ),
            Positioned(
              bottom: 160,
              left: -70,
              child: DekorKare(renk: r.vurgu, boyut: 170, aci: -0.2),
            ),
            Center(
              child: OmvilaLogo(
                renk: r.metinTers,
                amblem: 56,
                hazirAmblem: ref.watch(acilisAmblemiProvider),
                dikey: true,
                ters: true,
              ),
            ),
            Positioned(
              left: OmvilaBosluk.bosluk4,
              right: OmvilaBosluk.bosluk4,
              bottom:
                  MediaQuery.paddingOf(context).bottom + OmvilaBosluk.bosluk12,
              child: AcilisBelirme(
                child: Text(
                  'Randevularım bir arada',
                  textAlign: TextAlign.center,
                  style: OmvilaYazi.ikincil.copyWith(
                    color: r.metinTers.withValues(alpha: 0.8),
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

import 'package:flutter/material.dart';
import 'package:omvila_ui/theme/omvila_theme.dart';
import 'package:omvila_ui/theme/tema_tercihi.dart';
import 'package:omvila_ui/widgets/segment.dart';

/// Tema seçici: Açık / Koyu / Sistem segmenti ve açıklama. Açıklama
/// varsayılan olarak altta (işletme Ayarlar); müşteri ProfilTema alt
/// sayfasında üstte ([aciklamaUstte]). Seçim anında uygulanır.
class OmvilaTemaSecici extends StatelessWidget {
  /// Seçici.
  const OmvilaTemaSecici({
    required this.secili,
    required this.onSecildi,
    this.aciklamaUstte = false,
    super.key,
  });

  /// Geçerli tercih.
  final OmvilaTemaTercihi secili;

  /// Tercih değişti.
  final ValueChanged<OmvilaTemaTercihi> onSecildi;

  /// Açıklama segmentin üstünde.
  final bool aciklamaUstte;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final segment = OmvilaSegment<OmvilaTemaTercihi>(
      ogeler: [
        for (final t in OmvilaTemaTercihi.values)
          OmvilaSegmentOgesi(t, t.etiket),
      ],
      secili: secili,
      onSecildi: onSecildi,
    );
    final aciklama = Text(
      OmvilaTemaTercihi.aciklama,
      style: aciklamaUstte
          ? OmvilaYazi.govde.copyWith(color: r.metinIkincil)
          : OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: aciklamaUstte
          ? [aciklama, const SizedBox(height: OmvilaBosluk.bosluk4), segment]
          : [segment, const SizedBox(height: OmvilaBosluk.bosluk2), aciklama],
    );
  }
}

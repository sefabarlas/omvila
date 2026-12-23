import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/hints/data/hints_controller.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// İlk giriş ipucu kartı (TakvimIpucu, KaporaOnayIpucu, OdemeAlIpucu,
/// SiraIpucu, BeklemeIpucu; T-184). Kullanıcı ✕ ile kapatana kadar görünür;
/// kapatılınca bütün cihazlarda bir daha gösterilmez. Görüldüyse yer kaplamaz.
class HintCard extends ConsumerWidget {
  /// İpucu kartı.
  const new({
    required this.hint,
    required this.title,
    required this.body,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  /// İpucunun anahtarı.
  final HintKey hint;

  /// Kalın başlık ("Günler arasında geçin.").
  final String title;

  /// Açıklama.
  final String body;

  /// Kartın çevresindeki boşluk (görülünce boşluk da kalkar).
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(seenHintsProvider).contains(hint)) {
      return const SizedBox.shrink();
    }
    final r = context.omvilaRenkler;
    final style = OmvilaYazi.ikincil.copyWith(color: r.metin);
    return Padding(
      padding: padding,
      child: Semantics(
        container: true,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk3,
            OmvilaBosluk.bosluk1,
            OmvilaBosluk.bosluk3,
          ),
          decoration: BoxDecoration(
            color: r.bilgiZemin,
            borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(LucideIcons.lightbulb, size: 20, color: r.bilgi),
              ),
              const SizedBox(width: OmvilaBosluk.bosluk3),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$title ',
                          style: style.copyWith(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: body),
                      ],
                    ),
                    style: style,
                  ),
                ),
              ),
              IconButton(
                onPressed: () =>
                    ref.read(seenHintsProvider.notifier).markSeen(hint),
                tooltip: 'İpucunu kapat',
                visualDensity: VisualDensity.compact,
                icon: Icon(LucideIcons.x, size: 20, color: r.metinIkincil),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

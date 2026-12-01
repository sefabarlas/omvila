import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Başlıksız tam ekranların kapat (X) düğmesi (BeklemeTeklif, BeklemeDoldu,
/// Değerlendir): köşeleri yuvarlatılmış kare, `zemin-ikincil` dolgu.
class KapatDugmesi extends StatelessWidget {
  /// Düğme.
  const KapatDugmesi({required this.onPressed, super.key});

  /// Kapatır.
  final VoidCallback onPressed;

  /// AppBar `leadingWidth` için: soldan boşluk ve düğme.
  static const double genislik = OmvilaBosluk.bosluk3 + OmvilaBoyut.dokunmaMin;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final radius = BorderRadius.circular(OmvilaKose.koseMd);
    return Padding(
      padding: const EdgeInsets.only(left: OmvilaBosluk.bosluk3),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Tooltip(
          message: 'Kapat',
          child: Material(
            color: r.zeminIkincil,
            borderRadius: radius,
            child: InkWell(
              borderRadius: radius,
              onTap: onPressed,
              child: Semantics(
                button: true,
                label: 'Kapat',
                excludeSemantics: true,
                child: SizedBox.square(
                  dimension: OmvilaBoyut.dokunmaMin,
                  child: Icon(LucideIcons.x, size: 20, color: r.metin),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

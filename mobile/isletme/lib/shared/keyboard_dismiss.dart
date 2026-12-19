import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Klavyeyi kapatma (iOS sayı ve telefon klavyelerinde "Bitti" tuşu yok):
/// metin alanının dışına basmak ya da listeyi parmakla kaydırmak odağı
/// bırakır, alttaki eylem butonu yeniden görünür.
///
/// Hareket yarışına girmez (ham işaretçi dinleyicisi): butonlar, sürükleme ve
/// iki parmakla yakınlaştırma eskisi gibi çalışır. Başka bir metin alanına
/// basınca odak oraya geçer, klavye kapanmaz; alanın menüsüne ve seçim
/// tutamaçlarına basmak da odağı bırakmaz. Alana odaklanınca yapılan
/// kaydırma parmakla olmadığı için klavyeyi kapatmaz.
class KeyboardDismiss extends StatelessWidget {
  /// Klavyeyi kapatma.
  const new({required this.child, super.key});

  /// Uygulama.
  final Widget child;

  static void _unfocus() {
    // Odak düğümünün bağlamı EditableText'in içindeki Focus'tur.
    final focus = FocusManager.instance.primaryFocus;
    final context = focus?.context;
    if (context != null &&
        (context.widget is EditableText ||
            context.findAncestorWidgetOfExactType<EditableText>() != null)) {
      focus!.unfocus();
    }
  }

  /// Metin alanı ya da onun "Yapıştır" menüsü ve seçim tutamaçları: Flutter
  /// bunları alanla aynı dokunma grubuna koyar (TextFieldTapRegion). Menüye
  /// basınca odak bırakılırsa menü parmak kalkmadan kapanır, yapıştırma
  /// olmaz (#530).
  static bool _onTextField(PointerDownEvent event) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(result, event.position, event.viewId);
    return result.path.any(
      (entry) => switch (entry.target) {
        RenderEditable() => true,
        RenderTapRegion(:final groupId) => groupId == EditableText,
        _ => false,
      },
    );
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollStartNotification>(
        onNotification: (n) {
          if (n.dragDetails != null) {
            _unfocus();
          }

          return false;
        },
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            if (!_onTextField(event)) {
              _unfocus();
            }
          },
          child: child,
        ),
      );
}

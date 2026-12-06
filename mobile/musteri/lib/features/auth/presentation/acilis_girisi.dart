import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Açılış giriş hareketi (omvila_ui `AcilisGirisi`) bitti mi. Bitene kadar
/// yönlendirme açılışta kalır; sistem açılış ekranından sonraki ekrana geçiş
/// yarıda kesilmez.
final acilisGirisiProvider = NotifierProvider<AcilisGirisiDurumu, bool>(
  AcilisGirisiDurumu.new,
);

/// Açılış giriş hareketinin durumu.
class AcilisGirisiDurumu extends Notifier<bool> {
  @override
  bool build() => false;

  /// Hareket bitti.
  void bitti() => state = true;
}

/// `main`'de SVG'den çözülen açılış amblemi; ilk karede çizilir (omvila_ui
/// `OnYukluCizim`). Yoksa (testler) SVG widget'ı kullanılır.
final acilisAmblemiProvider = Provider<PictureInfo?>((ref) => null);

/// Açılış amblemini çözer (sistem açılış ekranı görünürken).
Future<PictureInfo> acilisAmbleminiYukle() =>
    vg.loadPicture(const SvgAssetLoader('assets/omvila-amblem-ters.svg'), null);

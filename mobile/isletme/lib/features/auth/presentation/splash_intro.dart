import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Açılış giriş hareketi (omvila_ui `AcilisGirisi`) bitti mi. Bitene kadar
/// yönlendirme açılışta kalır; sistem açılış ekranından sonraki ekrana geçiş
/// yarıda kesilmez.
final splashIntroProvider = NotifierProvider<SplashIntro, bool>(
  SplashIntro.new,
);

/// Açılış giriş hareketinin durumu.
class SplashIntro extends Notifier<bool> {
  @override
  bool build() => false;

  /// Hareket bitti.
  void done() => state = true;
}

/// `main`'de SVG'den çözülen açılış amblemi; ilk karede çizilir (omvila_ui
/// `OnYukluCizim`). Yoksa (testler) SVG widget'ı kullanılır.
final splashMarkProvider = Provider<PictureInfo?>((ref) => null);

/// Açılış amblemini çözer (sistem açılış ekranı görünürken).
Future<PictureInfo> loadSplashMark() =>
    vg.loadPicture(const SvgAssetLoader('assets/omvila-amblem-ters.svg'), null);

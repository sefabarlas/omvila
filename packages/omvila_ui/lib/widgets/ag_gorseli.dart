import 'package:material_ui/material_ui.dart';

/// Herkese açık görsel adresi (salon logosu `logoUrl`, personel fotoğrafı
/// `photoUrl`) için resim; [url] yoksa, yüklenirken ve yüklenemezse [yedek]
/// (baş harfler) görünür, kırık resim çizilmez. Kendi görünümü yoktur:
/// boyutu ve şekli (kırpma) çevreleyen kutu verir.
class AgGorseli extends StatelessWidget {
  /// Ağ görseli.
  const new({
    required this.url,
    required this.boyut,
    required this.yedek,
    super.key,
  });

  /// Görsel adresi; null veya boşsa yalnız [yedek].
  final String? url;

  /// Kenar (kare).
  final double boyut;

  /// Görsel yokken görünen içerik (baş harfler).
  final Widget yedek;

  /// Adres dolu mu (çağıran kutuyu buna göre kırpar).
  static bool varMi(String? url) => url != null && url.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final adres = url;
    if (adres == null || adres.isEmpty) {
      return yedek;
    }
    return Image.network(
      adres,
      width: boyut,
      height: boyut,
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, sync) =>
          frame == null && !sync ? Center(child: yedek) : child,
      errorBuilder: (context, error, stack) => Center(child: yedek),
    );
  }
}

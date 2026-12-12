import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Dekor şekillerinin yerleşimi: her ekranın tasarımındaki konum.
enum BrandBackdropLayout {
  /// Acilis: sağ üstte mercan, sol altta nane şekil.
  splash,

  /// Giris: sağda mercan, üstüne binen yarı saydam nane şekil.
  login,

  /// BildirimIzni: sağ altta mercan.
  permission,

  /// Kayit: kısa başlıkta sağ üstte mercan, üstüne binen nane şekil.
  signup,
}

/// Açılış, giriş ve bildirim izni ekranlarının petrol zemini ve eğik
/// yuvarlak kareleri (Acilis, Giris, BildirimIzni). Şekillerin tonu açık ve
/// koyu temada aynıdır (tasarım). Süsleme; ekran okuyucu okumaz.
class BrandBackdrop extends StatelessWidget {
  /// Zemin.
  const new({
    required this.child,
    this.layout = BrandBackdropLayout.splash,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  /// İçerik.
  final Widget child;

  /// Şekillerin yerleşimi.
  final BrandBackdropLayout layout;

  /// Alt köşeler (giriş ekranında yuvarlak).
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    // Mercan: kapak mercanının vurguyla açılmış tonu; nane: blok hapı
    // tonunun saydamı. İkisi de iki temada aynı değeri verir.
    final coral = Color.alphaBlend(
      r.vurgu.withValues(alpha: 0.3),
      r.kapakMercan,
    );
    final mint = r.blokMarkaHap;
    final shapes = switch (layout) {
      BrandBackdropLayout.splash => [
        Positioned(
          right: -69,
          top: 120,
          child: _Shape(color: coral, size: 240, angle: 0.2),
        ),
        Positioned(
          left: -40,
          bottom: 160,
          child: _Shape(
            color: mint.withValues(alpha: 0.4),
            size: 150,
            angle: -0.09,
          ),
        ),
      ],
      // Nane şekil mercanın üstüne biner. Yarı saydam boyama macOS ve
      // Linux'ta tonu farklı yuvarlar; renkler burada opak hesaplanır,
      // kesişim ayrı boyanır.
      BrandBackdropLayout.login || BrandBackdropLayout.signup => [
        Positioned.fill(
          child: ExcludeSemantics(
            child: CustomPaint(
              painter: _LoginShapesPainter(
                compact: layout == BrandBackdropLayout.signup,
                coral: coral,
                mintOnBackground: Color.alphaBlend(
                  mint.withValues(alpha: 0.55),
                  r.zeminMarka,
                ),
                mintOnCoral: Color.alphaBlend(
                  mint.withValues(alpha: 0.55),
                  coral,
                ),
              ),
            ),
          ),
        ),
      ],
      BrandBackdropLayout.permission => [
        Positioned(
          right: -104,
          bottom: -60,
          child: _Shape(color: coral, size: 240, angle: 0.2),
        ),
      ],
    };
    return ClipRRect(
      borderRadius: borderRadius,
      child: ColoredBox(
        color: r.zeminMarka,
        child: Stack(fit: StackFit.passthrough, children: [...shapes, child]),
      ),
    );
  }
}

/// Eğik yuvarlak kare; [angle] çeyrek tur cinsinden. Açılışta belirir
/// (`AcilisGirisi` dışında olduğu gibi çizilir).
class _Shape extends StatelessWidget {
  const new({required this.color, required this.size, required this.angle});

  final Color color;
  final double size;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return AcilisBelirme(
      child: ExcludeSemantics(
        child: Transform.rotate(
          angle: angle * math.pi / 2,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(size * 0.28),
            ),
          ),
        ),
      ),
    );
  }
}

/// Giris yerleşimi: sağda mercan, üstüne binen nane şekil. Konumlar
/// [_Shape] ile aynı ölçüdedir (sağdan ve üstten uzaklık, kenar, çeyrek tur).
class _LoginShapesPainter extends CustomPainter {
  new({
    required this.compact,
    required this.coral,
    required this.mintOnBackground,
    required this.mintOnCoral,
  });

  /// Kayit: şekiller kısa başlığa sığacak kadar küçük ve yukarıda.
  final bool compact;
  final Color coral;
  final Color mintOnBackground;
  final Color mintOnCoral;

  static Path _shape(
    Size canvas,
    double right,
    double top,
    double size,
    double angle,
  ) {
    final left = canvas.width - right - size;
    final rect = Rect.fromLTWH(left, top, size, size);
    final center = rect.center;
    final matrix = Matrix4.identity()
      ..translateByDouble(center.dx, center.dy, 0, 1)
      ..rotateZ(angle * math.pi / 2)
      ..translateByDouble(-center.dx, -center.dy, 0, 1);
    return (Path()..addRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(size * 0.28)),
        ))
        .transform(matrix.storage);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final coralPath = compact
        ? _shape(size, -34, 36, 150, 0.2)
        : _shape(size, -64, 118, 220, 0.2);
    final mintPath = compact
        ? _shape(size, 96, 118, 92, -0.09)
        : _shape(size, 71, 251, 118, -0.09);
    canvas
      ..drawPath(coralPath, Paint()..color = coral)
      ..drawPath(mintPath, Paint()..color = mintOnBackground)
      ..drawPath(
        Path.combine(PathOperation.intersect, coralPath, mintPath),
        Paint()..color = mintOnCoral,
      );
  }

  @override
  bool shouldRepaint(_LoginShapesPainter old) =>
      old.compact != compact ||
      old.coral != coral ||
      old.mintOnBackground != mintOnBackground ||
      old.mintOnCoral != mintOnCoral;
}

/// OMVILA amblemi, koyu zemin için (design-tokens omvila-amblem-ters.svg).
/// Uygulama ikonunun kare zemini ve iç boşluğu çizilmez: amblem verilen
/// boyutu doldurur, koyu temada arkasında kare görünmez.
class AppIcon extends StatelessWidget {
  /// İkon.
  const new({this.size = 56, super.key});

  /// Kenar.
  final double size;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/omvila-amblem-ters.svg',
      width: size,
      height: size,
      semanticsLabel: 'OMVILA',
    );
  }
}

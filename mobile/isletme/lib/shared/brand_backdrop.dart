import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Dekor şekillerinin yerleşimi: her ekranın tasarımındaki konum.
enum BrandBackdropLayout {
  /// Acilis: sağ üstte mercan, sol altta nane şekil.
  splash,

  /// Giris: sağda mercan, üstüne binen yarı saydam nane şekil.
  login,

  /// BildirimIzni: sağ altta mercan.
  permission,
}

/// Açılış, giriş ve bildirim izni ekranlarının petrol zemini ve eğik
/// yuvarlak kareleri (Acilis, Giris, BildirimIzni). Şekillerin tonu açık ve
/// koyu temada aynıdır (tasarım). Süsleme; ekran okuyucu okumaz.
class BrandBackdrop extends StatelessWidget {
  /// Zemin.
  const BrandBackdrop({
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
      BrandBackdropLayout.login => [
        Positioned(
          right: -64,
          top: 118,
          child: _Shape(color: coral, size: 220, angle: 0.2),
        ),
        Positioned(
          right: 71,
          top: 251,
          child: _Shape(
            color: mint.withValues(alpha: 0.55),
            size: 118,
            angle: -0.09,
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
        child: Stack(
          fit: StackFit.passthrough,
          children: [...shapes, child],
        ),
      ),
    );
  }
}

/// Eğik yuvarlak kare; [angle] çeyrek tur cinsinden.
class _Shape extends StatelessWidget {
  const _Shape({required this.color, required this.size, required this.angle});

  final Color color;
  final double size;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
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
    );
  }
}

/// OMVILA amblemi, koyu zemin için (design-tokens omvila-amblem-ters.svg).
/// Uygulama ikonunun kare zemini ve iç boşluğu çizilmez: amblem verilen
/// boyutu doldurur, koyu temada arkasında kare görünmez.
class AppIcon extends StatelessWidget {
  /// İkon.
  const AppIcon({this.size = 56, super.key});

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

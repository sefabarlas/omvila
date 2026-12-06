// Açılış girişi: sistem açılış ekranından Flutter açılış ekranına kesintisiz
// geçiş (design/ekranlar/*-uygulamasi/Acilis.png). Sistem açılış ekranı
// (packages/design-tokens/scripts/app-icons.ts) marka zemininde yalnız
// amblemi, ekranın tam ortasında ve Flutter'daki boyda çizer. Flutter'ın ilk
// karesi aynı görüntüyle başlar; amblem tasarımdaki yerine kayar, yazılar ve
// dekor şekiller belirir.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:omvila_ui/motion.dart';
import 'package:omvila_ui/theme/omvila_theme.dart';

/// Açılış ekranının giriş hareketi. Altındaki [AcilisAmblemi] ilk karede
/// ekranın ortasında, [AcilisBelirme] görünmez çizilir; hareket bitince
/// [onBitti] çağrılır. Azaltılmış harekette kayma yoktur, yalnız kısa
/// opaklık geçişi kalır. Bu widget'ın dışında [AcilisAmblemi] ve
/// [AcilisBelirme] çocuklarını olduğu gibi çizer.
class AcilisGirisi extends StatefulWidget {
  /// Giriş.
  const AcilisGirisi({required this.child, this.onBitti, super.key});

  /// Açılış ekranının içeriği.
  final Widget child;

  /// Hareket bitti (uygulama açılıştan sonraki ekrana geçebilir).
  final VoidCallback? onBitti;

  /// Hareket, ilk kare ekrana çizilince (sistem açılış ekranı kalkınca)
  /// başlar; yoksa ilk karenin yavaş çizildiği cihazda kaymanın başı görünmez.
  /// Widget testlerinde motor kare zamanını bildirmez; test yapılandırması
  /// (`flutter_test_config.dart`) bunu hemen dönen işlevle değiştirir.
  @visibleForTesting
  static Future<void> Function() ilkKareyiBekle = () =>
      WidgetsBinding.instance.waitUntilFirstFrameRasterized;

  @override
  State<AcilisGirisi> createState() => _AcilisGirisiState();
}

class _AcilisGirisiState extends State<AcilisGirisi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
  );
  late final CurvedAnimation _kayma = CurvedAnimation(
    parent: _controller,
    curve: OmvilaHareket.egriStandart,
  );
  late final CurvedAnimation _belirme = CurvedAnimation(
    parent: _controller,
    curve: OmvilaHareket.egriGiris,
  );
  bool _basladi = false;
  bool _kaymaVar = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_basladi) {
      return;
    }
    _basladi = true;
    _kaymaVar = !reduceMotion(context);
    _controller.duration = motionDuration(context, OmvilaHareket.sureYavas);
    AcilisGirisi.ilkKareyiBekle().then((_) {
      if (!mounted) {
        return;
      }
      _controller.forward().then((_) {
        if (mounted) {
          widget.onBitti?.call();
        }
      });
    });
  }

  @override
  void dispose() {
    _kayma.dispose();
    _belirme.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _AcilisKapsami(
    kayma: _kaymaVar ? _kayma : kAlwaysCompleteAnimation,
    belirme: _belirme,
    child: widget.child,
  );
}

class _AcilisKapsami extends InheritedWidget {
  const _AcilisKapsami({
    required this.kayma,
    required this.belirme,
    required super.child,
  });

  final Animation<double> kayma;
  final Animation<double> belirme;

  static _AcilisKapsami? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_AcilisKapsami>();

  @override
  bool updateShouldNotify(_AcilisKapsami old) =>
      old.kayma != kayma || old.belirme != belirme;
}

/// Açılış ekranının amblemi: [AcilisGirisi] başlarken ekranın tam ortasında
/// (sistem açılış ekranındaki yerinde) çizilir, tasarımdaki yerine kayar.
/// Yerleşimi değiştirmez; yalnız çizim kayar.
class AcilisAmblemi extends StatelessWidget {
  /// Amblem.
  const AcilisAmblemi({required this.child, super.key});

  /// Amblem widget'ı (sistem açılış ekranındaki boyda).
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final kapsam = _AcilisKapsami.of(context);
    if (kapsam == null) {
      return child;
    }
    return _OrtadanKayma(
      ilerleme: kapsam.kayma,
      ekranOrtasi: MediaQuery.sizeOf(context).center(Offset.zero),
      child: child,
    );
  }
}

/// [AcilisGirisi] sırasında belirir (yazılar, dekor şekiller).
class AcilisBelirme extends StatelessWidget {
  /// Belirme.
  const AcilisBelirme({required this.child, super.key});

  /// Belirecek içerik.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final kapsam = _AcilisKapsami.of(context);
    if (kapsam == null) {
      return child;
    }
    return FadeTransition(opacity: kapsam.belirme, child: child);
  }
}

class _OrtadanKayma extends SingleChildRenderObjectWidget {
  const _OrtadanKayma({
    required this.ilerleme,
    required this.ekranOrtasi,
    required super.child,
  });

  final Animation<double> ilerleme;
  final Offset ekranOrtasi;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOrtadanKayma(ilerleme, ekranOrtasi);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderOrtadanKayma renderObject,
  ) {
    renderObject
      ..ilerleme = ilerleme
      ..ekranOrtasi = ekranOrtasi;
  }
}

/// Çocuğu, merkezi ekranın ortasına denk gelecek kadar kaydırıp çizer;
/// kayma `1 - ilerleme` oranında azalır. Kayma çizim anında, yerleşimden
/// sonra ölçülür; ilk kare de doğru yerde çizilir.
class _RenderOrtadanKayma extends RenderProxyBox {
  _RenderOrtadanKayma(this._ilerleme, this._ekranOrtasi);

  Animation<double> _ilerleme;
  Animation<double> get ilerleme => _ilerleme;
  set ilerleme(Animation<double> value) {
    if (value == _ilerleme) {
      return;
    }
    if (attached) {
      _ilerleme.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _ilerleme = value;
    markNeedsPaint();
  }

  Offset _ekranOrtasi;
  Offset get ekranOrtasi => _ekranOrtasi;
  set ekranOrtasi(Offset value) {
    if (value == _ekranOrtasi) {
      return;
    }
    _ekranOrtasi = value;
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _ilerleme.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _ilerleme.removeListener(markNeedsPaint);
    super.detach();
  }

  /// Çizimdeki kayma (çocuğun konum dönüşümü de aynı kaymayı içerir).
  Offset get _kayma {
    final kalan = 1 - _ilerleme.value;
    if (kalan <= 0 || !hasSize) {
      return Offset.zero;
    }
    final merkez = localToGlobal(size.center(Offset.zero));
    return (_ekranOrtasi - merkez) * kalan;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset + _kayma);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final kayma = _kayma;
    transform.translateByDouble(kayma.dx, kayma.dy, 0, 1);
  }
}

/// Önceden hazırlanmış çizim (ör. `main`'de SVG'den çözülen amblem). SVG
/// widget'ı resmi ilk karede çizemez; açılış amblemi sistem açılış
/// ekranından boşluksuz geçsin diye ilk karede bununla çizilir.
class OnYukluCizim extends StatelessWidget {
  /// Çizim; [cizimBoyutu] resmin kendi boyutu, [boyut] ekrandaki kenar.
  const OnYukluCizim({
    required this.resim,
    required this.cizimBoyutu,
    required this.boyut,
    required this.etiket,
    super.key,
  });

  /// Resim.
  final ui.Picture resim;

  /// Resmin kendi boyutu.
  final Size cizimBoyutu;

  /// Ekrandaki kenar.
  final double boyut;

  /// Ekran okuyucu etiketi.
  final String etiket;

  @override
  Widget build(BuildContext context) => Semantics(
    label: etiket,
    image: true,
    child: CustomPaint(
      size: Size.square(boyut),
      painter: _CizimRessami(resim, cizimBoyutu),
    ),
  );
}

class _CizimRessami extends CustomPainter {
  _CizimRessami(this.resim, this.cizimBoyutu);

  final ui.Picture resim;
  final Size cizimBoyutu;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / cizimBoyutu.width, size.height / cizimBoyutu.height)
      ..drawPicture(resim)
      ..restore();
  }

  @override
  bool shouldRepaint(_CizimRessami old) =>
      old.resim != resim || old.cizimBoyutu != cizimBoyutu;
}

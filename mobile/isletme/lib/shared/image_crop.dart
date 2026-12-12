import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:omvila_isletme/shared/image_upload.dart';

/// Kırpılan görselin türü (ürün sahibi kararı, 6 Aralık 2026): fotoğraf ve
/// logoda çerçeve kare, galeride 4:3 (salon panelindeki GaleriKirp gibi).
enum CropTarget {
  /// Kendi fotoğrafı (Profilim): resim çerçeveyi her zaman doldurur, yuvarlak
  /// maske önizlemesi, çıktı JPEG.
  photo,

  /// Marka logosu (Ayarlar › İşletme): geniş logo sığsın diye resim
  /// çerçeveden küçük olacak kadar uzaklaştırılabilir; boş alan saydam, çıktı
  /// PNG.
  logo,

  /// Galeri fotoğrafı (Rezervasyon sayfası): 4:3 çerçeveyi her zaman doldurur,
  /// dikdörtgen önizleme, çıktı JPEG; 400 alt sınırı kısa kenara uygulanır.
  gallery;

  /// Çerçevenin en / boy oranı.
  double get aspect => this == gallery ? 4 / 3 : 1;

  /// Resim çerçeveyi her zaman doldurur (logo dışında).
  bool get covers => this != logo;
}

/// En fazla yakınlaştırma: çerçeveyi dolduran ölçeğin katı.
const cropMaxZoom = 8.0;

/// Ölçek = ekrandaki mantıksal piksel / kaynak pikseli. Fotoğrafta en küçük
/// ölçek çerçeveyi kaplar; logoda resmin tamamı çerçeveye sığar.
/// [side] çerçevenin enidir; boyu `side / target.aspect`.
double cropMinScale(Size source, double side, CropTarget target) {
  final height = side / target.aspect;
  final cover = math.max(side / source.width, height / source.height);
  final contain = math.min(side / source.width, height / source.height);
  return target.covers ? cover : contain;
}

/// En büyük ölçek ([cropMaxZoom] × kaplama).
double cropMaxScale(
  Size source,
  double side, [
  CropTarget target = CropTarget.photo,
]) =>
    math.max(side / source.width, side / target.aspect / source.height) *
    cropMaxZoom;

/// Resmin sol üst köşesinin çerçeveye göre konumu, sınırlar içinde: resim
/// çerçeveden büyükse çerçeve resmin dışına taşmaz, küçükse (yalnız logo)
/// resim çerçevenin dışına taşmaz.
Offset clampCropOffset(
  Offset offset,
  Size source,
  double scale,
  double side, [
  CropTarget target = CropTarget.photo,
]) {
  double clampAxis(double value, double extent, double frame) {
    final free = frame - extent;
    return value.clamp(math.min(0, free), math.max(0, free)).toDouble();
  }

  return Offset(
    clampAxis(offset.dx, source.width * scale, side),
    clampAxis(offset.dy, source.height * scale, side / target.aspect),
  );
}

/// Resmi çerçevede ortalayan konum.
Offset centeredCropOffset(
  Size source,
  double scale,
  double side, [
  CropTarget target = CropTarget.photo,
]) => Offset(
  (side - source.width * scale) / 2,
  (side / target.aspect - source.height * scale) / 2,
);

/// Kırpmanın çıktısı: boyutu ve resmin çıktıdaki yeri.
class CropPlan {
  /// Plan.
  const new({
    required this.outputSide,
    required this.imageRect,
    required this.contentSide,
    int? outputHeight,
  }) : outputHeight = outputHeight ?? outputSide;

  /// Çıktının eni (piksel) = min(kırpılan kaynak eni, 1024); karede kenar.
  final int outputSide;

  /// Çıktının boyu (karede [outputSide]).
  final int outputHeight;

  /// Resmin çıktı karesindeki yeri (çıktı pikseli); logoda kareden küçük
  /// olabilir, kalan alan saydamdır.
  final Rect imageRect;

  /// Kırpılan bölgenin kaynak resimdeki kenarı (dolgu sayılmaz; logoda resmin
  /// çerçeve içindeki uzun kenarı, galeride kısa kenarı).
  final double contentSide;

  /// 400 × 400 alt sınırı kırpılmış sonuca uygulanır; büyütme yapılmaz.
  bool get tooSmall => contentSide.round() < ImageUploadLimits.minSide;
}

/// Çerçeve ([side] mantıksal piksel) ve resmin konumu ([offset], [scale])
/// için çıktı planı.
CropPlan planCrop({
  required Size source,
  required double side,
  required double scale,
  required Offset offset,
  CropTarget target = CropTarget.photo,
}) {
  final height = side / target.aspect;
  // Çerçevenin kaynak pikseli cinsinden eni (logoda dolgu dahil).
  final frame = side / scale;
  final left = math.max(0, -offset.dx / scale);
  final top = math.max(0, -offset.dy / scale);
  final right = math.min(source.width, (side - offset.dx) / scale);
  final bottom = math.min(source.height, (height - offset.dy) / scale);
  final content = target == CropTarget.gallery
      ? math.min(right - left, bottom - top)
      : math.max(right - left, bottom - top);
  final output = math.max(
    1,
    math.min(frame.round(), ImageUploadLimits.maxSide),
  );
  final k = output / frame;
  return CropPlan(
    outputSide: output,
    outputHeight: math.max(1, (output / target.aspect).round()),
    imageRect: Rect.fromLTWH(
      offset.dx / scale * k,
      offset.dy / scale * k,
      source.width * k,
      source.height * k,
    ),
    contentSide: content,
  );
}

/// Görseli çözer ve kırpılmış hâlini kodlar (testte sahte).
class ImageCropper {
  /// Çözücü.
  const new();

  /// Dosyayı çözer (EXIF yönü dart:ui'da uygulanır).
  Future<ui.Image> decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  /// [plan]a göre çizer; fotoğraf ve galeri JPEG, logo PNG (saydam dolgu).
  Future<Uint8List> render(
    ui.Image image,
    CropPlan plan,
    CropTarget target,
  ) async {
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      plan.imageRect,
      Paint()..filterQuality = FilterQuality.high,
    );
    final picture = recorder.endRecording();
    final out = picture.toImageSync(plan.outputSide, plan.outputHeight);
    picture.dispose();
    try {
      if (target == CropTarget.logo) {
        final png = await out.toByteData(format: ui.ImageByteFormat.png);
        return png!.buffer.asUint8List();
      }

      final rgba = await out.toByteData();
      final width = plan.outputSide;
      final height = plan.outputHeight;
      final pixels = rgba!.buffer.asUint8List();
      return await Isolate.run(
        () => img.encodeJpg(
          img.Image.fromBytes(
            width: width,
            height: height,
            bytes: pixels.buffer,
            numChannels: 4,
          ),
          quality: 90,
        ),
      );
    } finally {
      out.dispose();
    }
  }
}

/// Kırpıcı (testte sahte).
final imageCropperProvider = Provider<ImageCropper>(
  (ref) => const ImageCropper(),
);

import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:omvila_isletme/shared/image_upload.dart';

/// Kırpılan görselin türü (ürün sahibi kararı, 6 Aralık 2026): ikisinde de
/// çerçeve karedir.
enum CropTarget {
  /// Kendi fotoğrafı (Profilim): resim çerçeveyi her zaman doldurur, yuvarlak
  /// maske önizlemesi, çıktı JPEG.
  photo,

  /// Marka logosu (Ayarlar › İşletme): geniş logo sığsın diye resim
  /// çerçeveden küçük olacak kadar uzaklaştırılabilir; boş alan saydam, çıktı
  /// PNG.
  logo,
}

/// En fazla yakınlaştırma: çerçeveyi dolduran ölçeğin katı.
const cropMaxZoom = 8.0;

/// Ölçek = ekrandaki mantıksal piksel / kaynak pikseli. Fotoğrafta en küçük
/// ölçek çerçeveyi kaplar; logoda resmin tamamı çerçeveye sığar.
double cropMinScale(Size source, double side, CropTarget target) {
  final cover = math.max(side / source.width, side / source.height);
  final contain = math.min(side / source.width, side / source.height);
  return target == CropTarget.photo ? cover : contain;
}

/// En büyük ölçek ([cropMaxZoom] × kaplama).
double cropMaxScale(Size source, double side) =>
    math.max(side / source.width, side / source.height) * cropMaxZoom;

/// Resmin sol üst köşesinin çerçeveye göre konumu, sınırlar içinde: resim
/// çerçeveden büyükse çerçeve resmin dışına taşmaz, küçükse (yalnız logo)
/// resim çerçevenin dışına taşmaz.
Offset clampCropOffset(Offset offset, Size source, double scale, double side) {
  double clampAxis(double value, double extent) {
    final free = side - extent;
    return value.clamp(math.min(0, free), math.max(0, free)).toDouble();
  }

  return Offset(
    clampAxis(offset.dx, source.width * scale),
    clampAxis(offset.dy, source.height * scale),
  );
}

/// Resmi çerçevede ortalayan konum.
Offset centeredCropOffset(Size source, double scale, double side) => Offset(
  (side - source.width * scale) / 2,
  (side - source.height * scale) / 2,
);

/// Kırpmanın çıktısı: kare kenarı ve resmin çıktıdaki yeri.
class CropPlan {
  /// Plan.
  const CropPlan({
    required this.outputSide,
    required this.imageRect,
    required this.contentSide,
  });

  /// Çıktının kenarı (piksel) = min(kırpılan kaynak kenarı, 1024).
  final int outputSide;

  /// Resmin çıktı karesindeki yeri (çıktı pikseli); logoda kareden küçük
  /// olabilir, kalan alan saydamdır.
  final Rect imageRect;

  /// Kırpılan bölgenin kaynak resimdeki kenarı (dolgu sayılmaz; logoda resmin
  /// çerçeve içindeki uzun kenarı).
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
}) {
  // Çerçevenin kaynak pikseli cinsinden kenarı (logoda dolgu dahil).
  final frame = side / scale;
  final left = math.max(0, -offset.dx / scale);
  final top = math.max(0, -offset.dy / scale);
  final right = math.min(source.width, (side - offset.dx) / scale);
  final bottom = math.min(source.height, (side - offset.dy) / scale);
  final content = math.max(right - left, bottom - top);
  final output = math.max(
    1,
    math.min(frame.round(), ImageUploadLimits.maxSide),
  );
  final k = output / frame;
  return CropPlan(
    outputSide: output,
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
  const ImageCropper();

  /// Dosyayı çözer (EXIF yönü dart:ui'da uygulanır).
  Future<ui.Image> decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes);
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  /// [plan]a göre çizer; fotoğraf JPEG, logo PNG (saydam dolgu).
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
    final out = picture.toImageSync(plan.outputSide, plan.outputSide);
    picture.dispose();
    try {
      if (target == CropTarget.logo) {
        final png = await out.toByteData(format: ui.ImageByteFormat.png);
        return png!.buffer.asUint8List();
      }

      final rgba = await out.toByteData();
      final side = plan.outputSide;
      final pixels = rgba!.buffer.asUint8List();
      return await Isolate.run(
        () => img.encodeJpg(
          img.Image.fromBytes(
            width: side,
            height: side,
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

import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:omvila_isletme/shared/image_crop.dart';

/// Eşzamanlı çizilmiş örnek görsel (fake-async testte de çalışır): üstte açık,
/// altta koyu bant ve ortada daire.
ui.Image sampleImage(int width, int height) {
  final recorder = ui.PictureRecorder();
  final w = width.toDouble();
  final h = height.toDouble();
  Canvas(recorder)
    ..drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFE9E0D0),
    )
    ..drawRect(
      Rect.fromLTWH(0, h * .7, w, h * .3),
      Paint()..color = const Color(0xFF0F6D64),
    )
    ..drawCircle(
      Offset(w / 2, h * .45),
      (w < h ? w : h) * .22,
      Paint()..color = const Color(0xFF241E18),
    );
  final picture = recorder.endRecording();
  final image = picture.toImageSync(width, height);
  picture.dispose();
  return image;
}

/// Kırpıcı yerine: çözülen görselin boyutu ayarlanır, çizim kaydedilir.
class FakeImageCropper implements ImageCropper {
  /// Seçilen görselin çözülmüş boyutu.
  Size decodedSize = const Size(1200, 900);

  /// Çözme hata versin.
  bool failDecode = false;

  /// Çizimin döndürdüğü içerik (null: hedefe göre JPEG/PNG imzası).
  Uint8List? renderResult;

  /// Kaydedilen çizimler.
  final renders = <({CropPlan plan, CropTarget target})>[];

  @override
  Future<ui.Image> decode(Uint8List bytes) async {
    if (failDecode) {
      throw Exception('decode');
    }

    return sampleImage(decodedSize.width.round(), decodedSize.height.round());
  }

  @override
  Future<Uint8List> render(
    ui.Image image,
    CropPlan plan,
    CropTarget target,
  ) async {
    renders.add((plan: plan, target: target));
    return renderResult ??
        (Uint8List(512)..setAll(
          0,
          target == CropTarget.photo
              ? const [0xFF, 0xD8, 0xFF]
              : const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
        ));
  }
}

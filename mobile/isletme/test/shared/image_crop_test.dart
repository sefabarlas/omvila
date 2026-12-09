import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:omvila_isletme/shared/image_crop.dart';
import 'package:omvila_isletme/shared/image_upload.dart';

import '../helpers/fake_cropper.dart';

// Kural: ürün sahibi kararı (6 Aralık 2026) — kare kırpma; fotoğraf çerçeveyi
// her zaman doldurur (en küçük ölçek = kaplama), logo sığacak kadar
// uzaklaşabilir (boş alan saydam); 400 alt sınırı kırpılan bölgenin kaynak
// kenarına uygulanır, büyütme yok (logoda dolgu sayılmaz); çıktı kenarı =
// min(kırpılan kaynak kenarı, 1024); fotoğraf JPEG, logo PNG.
void main() {
  const side = 300.0;

  group('en küçük ölçek', () {
    test('fotoğraf: kaplama (kısa kenar çerçeveyi doldurur)', () {
      expect(
        cropMinScale(const Size(1200, 900), side, CropTarget.photo),
        side / 900,
      );
    });

    test('logo: sığdırma (uzun kenar çerçeveye sığar)', () {
      expect(
        cropMinScale(const Size(1600, 400), side, CropTarget.logo),
        side / 1600,
      );
    });

    test('en büyük ölçek kaplamanın 8 katı', () {
      expect(cropMaxScale(const Size(1200, 900), side), side / 900 * 8);
    });
  });

  group('konum sınırı', () {
    const source = Size(1200, 900);

    test('fotoğraf: çerçevede boşluk kalmaz', () {
      const scale = side / 900;
      expect(
        clampCropOffset(const Offset(50, 50), source, scale, side),
        Offset.zero,
      );
      expect(
        clampCropOffset(const Offset(-500, -500), source, scale, side),
        const Offset(side - 1200 * scale, 0),
      );
    });

    test('logo: küçük resim çerçeve dışına taşmaz', () {
      const scale = side / 1600;
      const logo = Size(1600, 400);
      expect(
        clampCropOffset(const Offset(0, -40), logo, scale, side),
        Offset.zero,
      );
      expect(
        clampCropOffset(const Offset(0, 400), logo, scale, side),
        const Offset(0, side - 400 * scale),
      );
    });
  });

  group('plan', () {
    test('fotoğraf kaplama: kırpılan kenar 900, çıktı 900, büyütme yok', () {
      const source = Size(1200, 900);
      const scale = side / 900;
      final plan = planCrop(
        source: source,
        side: side,
        scale: scale,
        offset: centeredCropOffset(source, scale, side),
      );
      expect(plan.contentSide, closeTo(900, 1e-9));
      expect(plan.outputSide, 900);
      expect(plan.tooSmall, isFalse);
      expect(plan.imageRect.left, closeTo(-150, 1e-9));
      expect(plan.imageRect.top, closeTo(0, 1e-9));
      expect(plan.imageRect.width, closeTo(1200, 1e-9));
    });

    test('1024 sınırı: büyük kırpma 1024 kenara küçülür', () {
      const source = Size(2048, 1536);
      const scale = side / 1536;
      final plan = planCrop(
        source: source,
        side: side,
        scale: scale,
        offset: centeredCropOffset(source, scale, side),
      );
      expect(plan.contentSide, closeTo(1536, 1e-9));
      expect(plan.outputSide, ImageUploadLimits.maxSide);
      expect(plan.imageRect.width, closeTo(2048 * 1024 / 1536, 1e-6));
    });

    test('400 sınırı: yakınlaştırılan bölge 400 altındaysa hata', () {
      const source = Size(1200, 900);
      const scale = side / 900 * 3; // kırpılan kenar 300
      final plan = planCrop(
        source: source,
        side: side,
        scale: scale,
        offset: centeredCropOffset(source, scale, side),
      );
      expect(plan.contentSide, closeTo(300, 1e-9));
      expect(plan.tooSmall, isTrue);
    });

    test('tam 400 geçer', () {
      const source = Size(400, 400);
      final plan = planCrop(
        source: source,
        side: side,
        scale: side / 400,
        offset: Offset.zero,
      );
      expect(plan.tooSmall, isFalse);
      expect(plan.outputSide, 400);
    });

    test('logo sığdırma: dolgu sayılmaz, uzun kenar ölçülür', () {
      const logo = Size(1600, 400);
      const scale = side / 1600;
      final plan = planCrop(
        source: logo,
        side: side,
        scale: scale,
        offset: centeredCropOffset(logo, scale, side),
      );
      expect(plan.contentSide, closeTo(1600, 1e-9));
      expect(plan.outputSide, 1024);
      expect(plan.imageRect.width, closeTo(1024, 1e-6));
      expect(plan.imageRect.height, closeTo(256, 1e-6));
      expect(plan.imageRect.top, closeTo(384, 1e-6));
    });

    test(
      'logo uzaklaştırılmış: çerçeve kenarı kaynakta büyür, içerik aynı',
      () {
        const logo = Size(600, 300);
        const scale = side / 1200; // logo çerçevenin yarısı
        final plan = planCrop(
          source: logo,
          side: side,
          scale: scale,
          offset: centeredCropOffset(logo, scale, side),
        );
        expect(plan.contentSide, closeTo(600, 1e-9));
        expect(plan.outputSide, 1024);
        expect(plan.imageRect.width, closeTo(512, 1e-6));
      },
    );

    test('küçük logo: dolgu olsa da içerik 400 altıysa hata', () {
      const logo = Size(300, 100);
      const scale = side / 300;
      final plan = planCrop(
        source: logo,
        side: side,
        scale: scale,
        offset: centeredCropOffset(logo, scale, side),
      );
      expect(plan.tooSmall, isTrue);
    });
  });

  group('kodlama', () {
    testWidgets('fotoğraf JPEG, kare, çıktı kenarı plan kadar', (tester) async {
      final bytes = await tester.runAsync(() async {
        final image = sampleImage(600, 450);
        const scale = side / 450;
        final plan = planCrop(
          source: const Size(600, 450),
          side: side,
          scale: scale,
          offset: centeredCropOffset(const Size(600, 450), scale, side),
        );
        return await const ImageCropper().render(image, plan, CropTarget.photo);
      });
      expect(imageKindOf(bytes!), ImageKind.jpeg);
      final decoded = img.decodeJpg(bytes)!;
      expect(decoded.width, 450);
      expect(decoded.height, 450);
    });

    testWidgets('logo PNG, dolgu saydam', (tester) async {
      final bytes = await tester.runAsync(() async {
        final image = sampleImage(800, 400);
        const scale = side / 800;
        final plan = planCrop(
          source: const Size(800, 400),
          side: side,
          scale: scale,
          offset: centeredCropOffset(const Size(800, 400), scale, side),
        );
        return await const ImageCropper().render(image, plan, CropTarget.logo);
      });
      expect(imageKindOf(bytes!), ImageKind.png);
      final decoded = img.decodePng(bytes)!;
      expect(decoded.width, 800);
      expect(decoded.height, 800);
      expect(decoded.getPixel(4, 4).a, 0);
      expect(decoded.getPixel(400, 400).a, 255);
    });

    testWidgets('çözme: boyut', (tester) async {
      final image = await tester.runAsync(() async {
        final source = sampleImage(500, 420);
        final png = await source.toByteData(format: ui.ImageByteFormat.png);
        return await const ImageCropper().decode(png!.buffer.asUint8List());
      });
      expect(image!.width, 500);
      expect(image.height, 420);
    });
  });
}

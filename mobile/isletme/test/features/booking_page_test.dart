import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/setup/presentation/booking_page_screen.dart';
import 'package:omvila_isletme/shared/image_crop.dart';
import 'package:omvila_isletme/shared/image_upload.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (RezervasyonSayfasi), sözleşme BookingPageSettingsUpdate:
// bağlantı adı küçük harf, rakam ve tire (3–60); başka işletmenin adı 409
// slug_unavailable alanın altında; kaydetme If-Match ile; kopyalama
// kurulumdaki "bağlantıyı paylaş" adımını tamamlar.
void main() {
  const path = '/api/v1/manage/brand/booking-page';
  const events = '/api/v1/manage/onboarding/events';
  const brandPath = '/api/v1/manage/brand';
  const galleryPath = '/api/v1/manage/brand/gallery';

  Future<Harness> open(WidgetTester tester, {int gallery = 3}) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', path, bookingPageJson)
        ..reply('GET', brandPath, brandJson(gallery: gallery))
        ..reply('POST', events, null, status: 204),
    );
    await tester.scrollUntilVisible(
      find.text('Rezervasyon sayfası'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Rezervasyon sayfası'));
    await tester.pumpAndSettle();
    return h;
  }

  /// Rezervasyon sayfasının listesi (altta Menü'nün listesi ve metin
  /// alanlarının kendi kaydırıcıları da var).
  final pageList = find
      .descendant(
        of: find.byType(BookingPageScreen),
        matching: find.byType(Scrollable),
      )
      .first;

  Map<String, Object?> putBody(Harness h) =>
      h.api.to('PUT', path).single.body! as Map<String, Object?>;

  testWidgets('bağlantı; kopyala kurulum olayını yazar', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final h = await open(tester);
    expect(find.text('omvila.com/kuafor-defne'), findsOneWidget);
    await tester.tap(find.text('Kopyala'));
    await tester.pumpAndSettle();
    expect(copied, 'https://omvila.com/kuafor-defne');
    expect(find.text('Bağlantı kopyalandı'), findsOneWidget);
    expect(h.api.to('POST', events).single.body, {
      'event': 'BookingLinkCopied',
    });
  });

  testWidgets('görünüm ve not If-Match ile kaydedilir', (tester) async {
    final h = await open(tester);
    h.api.reply('PUT', path, bookingPageJson);
    await tester.scrollUntilVisible(
      find.text('Fiyatları göster'),
      200,
      scrollable: pageList,
    );
    await tester.ensureVisible(find.text('Fiyatları göster'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Mercan kapak'));
    await tester.tap(find.text('Fiyatları göster'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Kuafor-Defne2');
    await tester.scrollUntilVisible(
      find.text('Müşteriye not'),
      200,
      scrollable: pageList,
    );
    await tester.enterText(
      find.byType(TextField).last,
      ' Randevudan 10 dakika önce gelin. ',
    );
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(h.api.to('PUT', path).single.header('If-Match'), 'v1');
    expect(putBody(h), {
      'slug': 'kuafor-defne2',
      'coverColor': 'mercan',
      'showReviews': true,
      'showPrices': false,
      'preAppointmentNote': 'Randevudan 10 dakika önce gelin.',
    });
    expect(find.text('Kaydedildi'), findsOneWidget);
  });

  testWidgets('bağlantı adı kuralı ve 409 slug_unavailable', (tester) async {
    final h = await open(tester);
    await tester.scrollUntilVisible(
      find.text('Bağlantı adı'),
      200,
      scrollable: pageList,
    );
    await tester.ensureVisible(find.byType(TextField).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'ab');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(
      find.text('Küçük harf, rakam ve tire kullanın; 3–60 karakter.'),
      findsOneWidget,
    );
    expect(h.api.to('PUT', path), isEmpty);
    h.api.reply('PUT', path, {'code': 'slug_unavailable'}, status: 409);
    await tester.enterText(find.byType(TextField).first, 'kuafor-alya');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(find.text('Bu bağlantı adı kullanılamıyor.'), findsOneWidget);
  });

  group('QR kartı ve hikâye görseli', () {
    /// PNG başlığından en ve boy.
    (int, int) pngSize(Uint8List png) {
      final data = ByteData.sublistView(png);
      return (data.getUint32(16), data.getUint32(20));
    }

    Future<void> share(WidgetTester tester, String label) async {
      await tester.ensureVisible(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('QR kartı: PNG paylaşılır, QrDownloaded yazılır', (
      tester,
    ) async {
      final h = await open(tester);
      await share(tester, 'QR kartı');
      final shared = h.sharedImages.single;
      expect(shared.fileName, 'kuafor-defne-qr-kart.png');
      expect(pngSize(shared.png), (1680, 2380));
      expect(h.api.to('POST', events).single.body, {'event': 'QrDownloaded'});
    });

    testWidgets('Hikâye görseli: 1080 × 1920 PNG, StoryImageDownloaded', (
      tester,
    ) async {
      final h = await open(tester);
      await share(tester, 'Hikâye görseli');
      final shared = h.sharedImages.single;
      expect(shared.fileName, 'kuafor-defne-hikaye.png');
      expect(pngSize(shared.png), (1080, 1920));
      expect(h.api.to('POST', events).single.body, {
        'event': 'StoryImageDownloaded',
      });
    });
  });

  group('galeri', () {
    PickedImage jpeg() => PickedImage(
      bytes: Uint8List(1024)..setAll(0, const [0xFF, 0xD8, 0xFF]),
      name: 'IMG_0002.HEIC.jpg',
    );

    Future<void> cropAndSave(WidgetTester tester) async {
      await tester.pumpAndSettle();
      expect(find.text('Fotoğrafı kırpın'), findsOneWidget);
      await tester.tap(find.text('Kaydet').last);
      await tester.pumpAndSettle();
    }

    testWidgets('ekler: 4:3 kırpılmış JPEG, sürüm önce okunur', (tester) async {
      final h = await open(tester);
      h.imagePicker = () async => jpeg();
      h.api.reply('POST', galleryPath, brandJson(version: '4', gallery: 4));
      await tester.tap(find.bySemanticsLabel('Fotoğraf ekle'));
      await cropAndSave(tester);
      final render = h.cropper.renders.single;
      expect(render.target, CropTarget.gallery);
      // 1200 × 900 4:3 çerçeveyi tam doldurur; en 1024'e küçülür.
      expect(render.plan.outputSide, 1024);
      expect(render.plan.outputHeight, 768);
      expect(render.plan.contentSide.round(), 900);
      final post = h.api.to('POST', galleryPath).single;
      expect(post.header('If-Match'), '3');
      expect(post.body! as String, contains('name="photo"'));
      expect(post.body! as String, contains('image/jpeg'));
      expect(find.text('Fotoğraf eklendi'), findsOneWidget);
    });

    testWidgets('küçük fotoğraf yüklenmez; sunucu sınırı metni', (
      tester,
    ) async {
      final h = await open(tester);
      h.imagePicker = () async => jpeg();
      h.cropper.decodedSize = const Size(600, 300);
      await tester.tap(find.bySemanticsLabel('Fotoğraf ekle'));
      await cropAndSave(tester);
      // Kısa kenar 300: kırpma sayfasında kalır.
      expect(
        find.text('Fotoğraf en az 400 × 400 piksel olmalı.'),
        findsOneWidget,
      );
      expect(h.cropper.renders, isEmpty);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(h.api.to('POST', galleryPath), isEmpty);
      h.cropper.decodedSize = const Size(1200, 900);
      h.api.reply('POST', galleryPath, {
        'code': 'validation_failed',
        'errors': {
          'photo': ['limit_reached'],
        },
      }, status: 400);
      await tester.tap(find.bySemanticsLabel('Fotoğraf ekle'));
      await cropAndSave(tester);
      expect(find.text('En fazla 10 fotoğraf eklenebilir.'), findsOneWidget);
    });

    testWidgets('dokununca sağa taşı ve kaldır', (tester) async {
      final h = await open(tester);
      // T-191 (7): galeri metni her işletme türüne uyar.
      expect(find.textContaining('İşletme kartında görünür.'), findsOneWidget);
      h.api
        ..reply(
          'PUT',
          '$galleryPath/order',
          brandJson(version: '4', gallery: 3),
        )
        ..reply(
          'DELETE',
          '$galleryPath/${galleryPhotoId(2)}',
          brandJson(version: '5', gallery: 2),
        );
      await tester.tap(find.bySemanticsLabel('İşletme fotoğrafı 1 / 3'));
      await tester.pumpAndSettle();
      expect(find.text('Fotoğraf 1 / 3'), findsOneWidget);
      await tester.tap(find.text('Sağa taşı'));
      await tester.pumpAndSettle();
      final put = h.api.to('PUT', '$galleryPath/order').single;
      expect(put.header('If-Match'), '3');
      expect(put.body, {
        'photoIds': [galleryPhotoId(2), galleryPhotoId(1), galleryPhotoId(3)],
      });
      await tester.tap(find.bySemanticsLabel('İşletme fotoğrafı 2 / 3'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fotoğrafı kaldır'));
      await tester.pumpAndSettle();
      expect(
        h.api.to('DELETE', '$galleryPath/${galleryPhotoId(2)}'),
        hasLength(1),
      );
      expect(find.text('Fotoğraf kaldırıldı'), findsOneWidget);
    });

    testWidgets('basılı tutup sürükleyince sıra kaydedilir', (tester) async {
      final h = await open(tester);
      h.api.reply('PUT', '$galleryPath/order', brandJson(gallery: 3));
      final from = tester.getCenter(
        find.bySemanticsLabel('İşletme fotoğrafı 3 / 3'),
      );
      final to = tester.getCenter(
        find.bySemanticsLabel('İşletme fotoğrafı 1 / 3'),
      );
      final gesture = await tester.startGesture(from);
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveTo(to);
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(h.api.to('PUT', '$galleryPath/order').single.body, {
        'photoIds': [galleryPhotoId(3), galleryPhotoId(1), galleryPhotoId(2)],
      });
    });

    testWidgets('10 fotoğrafta ekleme kutusu yok', (tester) async {
      await open(tester, gallery: 10);
      expect(find.bySemanticsLabel('Fotoğraf ekle'), findsNothing);
    });
  });
}

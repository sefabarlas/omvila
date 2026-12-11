import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (RezervasyonSayfasi), sözleşme BookingPageSettingsUpdate:
// bağlantı adı küçük harf, rakam ve tire (3–60); başka işletmenin adı 409
// slug_unavailable alanın altında; kaydetme If-Match ile; kopyalama
// kurulumdaki "bağlantıyı paylaş" adımını tamamlar.
void main() {
  const path = '/api/v1/manage/brand/booking-page';
  const events = '/api/v1/manage/onboarding/events';

  Future<Harness> open(WidgetTester tester) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', path, bookingPageJson)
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
    await tester.enterText(find.byType(TextField).first, 'Kuafor-Defne2');
    await tester.tap(find.bySemanticsLabel('Mercan kapak'));
    await tester.tap(find.text('Fiyatları göster'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Müşteriye not'),
      200,
      scrollable: find.byType(Scrollable).first,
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
}

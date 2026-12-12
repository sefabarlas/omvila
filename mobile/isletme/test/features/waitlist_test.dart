import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/waitlist/data/waitlist_repository.dart';

import '../helpers/appointment_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/waitlist_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-05 (bekleme listesi), dilim-10 (Bekleme, BeklemeBos,
// BeklemeSaatOner): waitlist.manage; tercih ve bekleme süresi metinleri
// panelle aynı; kalan teklif süresi sunucunun "şimdi"sine göre; "Teklifi
// geri al" ve "Saat öner" If-Match ile; saat dolduysa öneriler yenilenir.
void main() {
  const listPath = '/api/v1/manage/waitlist';
  const slotsPath = '/api/v1/manage/branches/$branchId/availability/slots';

  Future<Harness> open(
    WidgetTester tester, {
    Map<String, Object?>? list,
    Map<String, Object?>? session,
    void Function(FakeApi api)? setup,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      session: session,
      setup: (api) {
        api
          ..reply('GET', '/api/v1/manage/me/commission-summary', {
            'code': 'not_found',
          }, status: 404)
          ..reply('GET', listPath, list ?? waitlistJson())
          ..on(
            'POST',
            slotsPath,
            (r) => FakeResponse(
              200,
              waitlistSlotsJson((r.body! as Map)['date']! as String),
            ),
          );
        setup?.call(api);
      },
    );
    await tester.scrollUntilVisible(
      find.text('Bekleme listesi'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Bekleme listesi'));
    await tester.pumpAndSettle();
    return h;
  }

  test('tercih etiketi', () {
    expect(
      preferenceLabel(
        ['2026-11-27', '2026-11-28'],
        [WaitlistTimeWindow.morning],
      ),
      'Cum–Cmt · sabah',
    );
    expect(preferenceLabel(const [], const []), 'Herhangi bir gün');
    expect(
      preferenceLabel([
        '2026-11-26',
        '2026-11-28',
      ], WaitlistTimeWindow.values.take(3).toList()),
      'Per, Cmt',
    );
    expect(waitingSinceLabel('2026-11-25', '2026-11-25'), 'bugün eklendi');
  });

  testWidgets('personelde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Bekleme listesi'), findsNothing);
  });

  testWidgets('liste: özet, teklif notu, satırlar', (tester) async {
    final h = await open(tester);
    expect(
      h.api.to('GET', listPath).single.options.queryParameters['branchId'],
      branchId,
    );
    expect(find.text('Kadıköy · 2 kişi bekliyor'), findsOneWidget);
    expect(find.text('en eskisi 6 gündür'), findsOneWidget);
    expect(
      find.textContaining('Nur Ateş için teklif gönderildi, 11 dakika'),
      findsOneWidget,
    );
    expect(find.text('Teklif gönderildi'), findsOneWidget);
    expect(find.text('Cum–Cmt · sabah\n3 gündür bekliyor'), findsOneWidget);
    expect(
      find.text('Herhangi bir gün · öğleden sonra\n6 gündür bekliyor'),
      findsOneWidget,
    );
    expect(find.textContaining('teklif 15 dakika sonra'), findsOneWidget);
  });

  testWidgets('boş: Bekleyen yok', (tester) async {
    await open(tester, list: waitlistJson(empty: true));
    expect(find.text('Bekleyen yok'), findsOneWidget);
  });

  testWidgets('Teklifi geri al: If-Match, liste tazelenir', (tester) async {
    final h = await open(
      tester,
      setup: (api) => api.reply(
        'POST',
        '$listPath/$nurEntryId/offer/withdraw',
        (waitlistJson()['items']! as List).first,
      ),
    );
    await tester.tap(find.text('Teklifi geri al'));
    await tester.pumpAndSettle();
    final post = h.api.to('POST', '$listPath/$nurEntryId/offer/withdraw');
    expect(post.single.header('If-Match'), 'W/"5"');
    expect(find.text('Teklif geri alındı.'), findsOneWidget);
    expect(h.api.to('GET', listPath), hasLength(2));
  });

  group('Saat öner', () {
    testWidgets('üç gün önerilir; seçilen saat gönderilir', (tester) async {
      final h = await open(
        tester,
        setup: (api) => api.reply(
          'POST',
          '$listPath/$tugbaEntryId/offer',
          (waitlistJson()['items']! as List).last,
        ),
      );
      await tester.tap(find.text('Saat öner'));
      await tester.pumpAndSettle();
      expect(h.api.to('POST', slotsPath), hasLength(3));
      expect(find.text('Çarşamba 25 Kasım · 15:30'), findsOneWidget);
      expect(find.text('Cuma 27 Kasım · 15:30'), findsOneWidget);
      expect(find.text('Defne · 1 sa 30 dk'), findsNWidgets(3));

      await tester.tap(find.text('Perşembe 26 Kasım · 15:30'));
      await tester.pump();
      await tester.tap(find.text('Teklifi gönder'));
      await tester.pumpAndSettle();
      final post = h.api.to('POST', '$listPath/$tugbaEntryId/offer').single;
      expect(post.header('If-Match'), 'W/"5"');
      expect(post.body, {
        'startUtc': '2026-11-26T12:30:00.000Z',
        'staffId': defneId,
      });
      expect(find.text('Teklif gönderildi.'), findsOneWidget);
    });

    testWidgets('saat dilimine uymayan saat önerilmez', (tester) async {
      await open(
        tester,
        setup: (api) => api.on(
          'POST',
          slotsPath,
          (r) => FakeResponse(
            200,
            waitlistSlotsJson(
              (r.body! as Map)['date']! as String,
              morning: true,
            ),
          ),
        ),
      );
      await tester.tap(find.text('Saat öner'));
      await tester.pumpAndSettle();
      expect(find.textContaining('uyan boş saat yok'), findsOneWidget);
    });
  });
}

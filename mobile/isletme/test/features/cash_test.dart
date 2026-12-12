import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/ui.dart';

import '../helpers/cash_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (Kasa, KasaBos, GunKapat), roller-yetkiler.md: Kasa
// payment.collect, Günü kapat cash.close ile; beklenen nakit sunucudan;
// fark varsa açıklama zorunlu; Idempotency-Key; gün zaten kapatıldıysa
// kasa tazelenir. OMVILA ödeme almaz.
void main() {
  const cashPath = '/api/v1/manage/cash';
  const closePath = '/api/v1/manage/cash/close';

  Map<String, Object?> without(String permission) => {
    ...ownerSessionJson,
    'permissions': [
      for (final p in ownerSessionJson['permissions']! as List<Object?>)
        if (p != permission) p,
    ],
  };

  Future<Harness> open(
    WidgetTester tester, {
    Map<String, Object?>? day,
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
          ..reply('GET', cashPath, day ?? cashDayJson());
        setup?.call(api);
      },
    );
    await tapCentered(tester, find.text('Kasa'));
    await tester.pumpAndSettle();
    return h;
  }

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(LabeledField, label),
    matching: find.byType(TextField),
  );

  testWidgets('Menü: Kasa satırı payment.collect ister', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Kasa'), findsNothing);
    expect(find.text('İşletme'), findsNothing);
  });

  testWidgets('dolu: yöntem kartları, tahsilatlar, bugünün kasası', (
    tester,
  ) async {
    final h = await open(tester);
    final get = h.api.to('GET', cashPath).single.options.queryParameters;
    expect(get['date'], '2026-11-25');
    expect(find.text('Çarşamba, 25 Kasım · gün açık'), findsOneWidget);
    expect(find.text('10.440 ₺'), findsOneWidget);
    expect(find.text('14 ödeme'), findsOneWidget);
    expect(find.text('3.450 ₺'), findsOneWidget);
    expect(find.text('kasada olmalı'), findsOneWidget);
    expect(find.text('500 ₺ ödeme · 600 ₺ kapora'), findsOneWidget);
    expect(find.text('Boya ve fön · kalan'), findsOneWidget);
    expect(find.text('Kapora · 14:30 randevusu'), findsOneWidget);
    expect(find.text('Paketten'), findsOneWidget);
    expect(find.text('12:05'), findsOneWidget);
    expect(find.text('Günü kapat'), findsOneWidget);
  });

  testWidgets('boş gün: boş durum, Günü kapat yok', (tester) async {
    await open(tester, day: emptyCashDayJson());
    expect(find.text('Bugün henüz tahsilat yok'), findsOneWidget);
    expect(find.text('Bugünkü randevular'), findsOneWidget);
    expect(find.text('Günü kapat'), findsNothing);
  });

  testWidgets('kapatılmış gün: sayım özeti, Günü kapat yok', (tester) async {
    await open(tester, day: closedCashDayJson());
    expect(find.text('Çarşamba, 25 Kasım · gün kapatıldı'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Gün kapatıldı'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Defne Kaya · 20:10'), findsOneWidget);
    expect(find.text('−50 ₺'), findsOneWidget);
    expect(find.text('Fark açıklaması: Bozuk para verildi'), findsOneWidget);
    expect(find.text('Günü kapat'), findsNothing);
  });

  testWidgets('cash.close izni yoksa Günü kapat yok', (tester) async {
    await open(tester, session: without('cash.close'));
    expect(find.text('Tahsilatlar'), findsOneWidget);
    expect(find.text('Günü kapat'), findsNothing);
  });

  group('Günü kapat', () {
    Future<Harness> openSheet(WidgetTester tester) async {
      final h = await open(
        tester,
        setup: (api) => api.reply('POST', closePath, closedCashDayJson()),
      );
      await tester.tap(find.text('Günü kapat'));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('fark varsa açıklama zorunlu; sonra gönderilir', (
      tester,
    ) async {
      final h = await openSheet(tester);
      expect(
        find.text('Çarşamba, 25 Kasım · kasadaki nakdi sayın.'),
        findsOneWidget,
      );
      await tester.enterText(field('Sayılan nakit'), '3400');
      await tester.pump();
      expect(find.text('−50 ₺'), findsOneWidget);
      await tester.tap(find.text('Günü kapat').last);
      await tester.pumpAndSettle();
      expect(find.text('Fark var. Nedenini yazın.'), findsOneWidget);
      expect(h.api.to('POST', closePath), isEmpty);

      await tester.enterText(field('Fark açıklaması'), 'Bozuk para verildi');
      await tester.tap(find.text('Günü kapat').last);
      await tester.pumpAndSettle();
      final post = h.api.to('POST', closePath).single;
      expect(post.header('Idempotency-Key'), isNotEmpty);
      expect(post.body, {
        'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
        'date': '2026-11-25',
        'countedCash': {'amountMinor': 340000, 'currency': 'TRY'},
        'differenceNote': 'Bozuk para verildi',
      });
      expect(find.text('Gün kapatıldı.'), findsOneWidget);
      expect(h.api.to('GET', cashPath), hasLength(2));
    });

    testWidgets('fark yoksa açıklamasız kapatılır', (tester) async {
      final h = await openSheet(tester);
      await tester.enterText(field('Sayılan nakit'), '3450');
      await tester.pump();
      await tester.tap(find.text('Günü kapat').last);
      await tester.pumpAndSettle();
      final body = h.api.to('POST', closePath).single.body! as Map;
      expect(body['countedCash'], {'amountMinor': 345000, 'currency': 'TRY'});
      expect(body['differenceNote'], isNull);
    });

    testWidgets('gün zaten kapatıldıysa kasa tazelenir', (tester) async {
      final h = await open(
        tester,
        setup: (api) => api.reply('POST', closePath, {
          'code': 'cash_day_already_closed',
        }, status: 409),
      );
      await tester.tap(find.text('Günü kapat'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Sayılan nakit'), '3450');
      await tester.tap(find.text('Günü kapat').last);
      await tester.pumpAndSettle();
      expect(find.text('Sayılan nakit'), findsNothing);
      expect(h.api.to('GET', cashPath), hasLength(2));
    });
  });
}

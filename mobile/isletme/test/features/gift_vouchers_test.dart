import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/gift_vouchers/data/gift_voucher_repository.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/gift_voucher_fixtures.dart';
import '../helpers/open_tab.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-09 (hediye çeki), dilim-10 (HediyeCekleri): payment.collect
// ile Menü satırı; süzgeç ve kod parçası sunucuya gider (tire ve boşluk
// yok sayılır); 30 gün içinde biten aktif çekin son günü uyarı renginde.
void main() {
  const listPath = '/api/v1/manage/gift-vouchers';

  Future<Harness> open(
    WidgetTester tester, {
    Map<String, Object?>? page,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', listPath, page ?? voucherPageJson()),
    );
    await tester.scrollUntilVisible(
      find.text('Hediye çekleri'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Hediye çekleri'));
    await tester.pumpAndSettle();
    return h;
  }

  test('kod araması ve süresi yaklaşan', () {
    expect(codeQuery(' 7k4m-q2 '), '7K4MQ2');
    expect(shortDateWithYear('2027-11-25'), '25 Kas 2027');
  });

  testWidgets('personelde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Hediye çekleri'), findsNothing);
  });

  testWidgets('liste: bloklar, satırlar, süzgeç ve arama', (tester) async {
    final h = await open(tester);
    expect(
      h.api.to('GET', listPath).single.options.queryParameters['status'],
      'Active',
    );
    expect(find.text('18'), findsOneWidget);
    expect(find.text('7K4M-Q2PX'), findsOneWidget);
    expect(
      find.text('Nur Ateş · son gün 25 Kas 2027', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('Alıcı yok · son gün 1 Ara 2026', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('üzerinden'), findsNWidgets(3));

    await tester.tap(find.text('Kullanıldı'));
    await tester.pumpAndSettle();
    expect(
      h.api.to('GET', listPath).last.options.queryParameters['status'],
      'Redeemed',
    );

    await tester.enterText(find.byType(TextField), 'h4qa-9');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(
      h.api.to('GET', listPath).last.options.queryParameters['q'],
      'H4QA9',
    );
  });

  testWidgets('hiç çek yoksa boş hâl', (tester) async {
    await open(tester, page: voucherPageJson(items: const []));
    expect(find.text('Henüz hediye çeki yok'), findsOneWidget);
  });
}

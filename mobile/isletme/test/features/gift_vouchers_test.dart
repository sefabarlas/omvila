import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/gift_vouchers/data/gift_voucher_repository.dart';

import '../helpers/appointment_fixtures.dart';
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
    void Function(FakeApi api)? setup,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) {
        api
          ..reply('GET', '/api/v1/manage/me/commission-summary', {
            'code': 'not_found',
          }, status: 404)
          ..reply('GET', listPath, page ?? voucherPageJson());
        setup?.call(api);
      },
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

  test('tutar kuralı', () {
    expect(giftVoucherAmountError(null), 'Tutarı tam lira yazın: 1.000');
    expect(giftVoucherAmountError(100050), 'Tutarı tam lira yazın: 1.000');
    expect(giftVoucherAmountError(4000), isNotNull);
    expect(giftVoucherAmountError(100000), isNull);
  });

  testWidgets('çek sat: tutar denetimi, müşteri, yöntem; gövde', (
    tester,
  ) async {
    final h = await open(
      tester,
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/customers', customersJson())
        ..reply('POST', listPath, {
          ...voucherJson(
            id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd009',
            code: 'C2XW-T5RB',
          ),
          'paymentMethod': 'Cash',
          'redemptions': <Object?>[],
        }, status: 201),
    );
    await tester.tap(find.text('Hediye çeki sat'));
    await tester.pumpAndSettle();
    expect(find.text("25 Kasım 2027'ye kadar"), findsOneWidget);
    await tester.tap(find.text('Çeki oluştur'));
    await tester.pumpAndSettle();
    expect(find.text('Tutarı tam lira yazın: 1.000'), findsOneWidget);
    expect(h.api.to('POST', listPath), isEmpty);

    await tester.enterText(find.byType(TextField), '1000');
    await tester.tap(find.text('Müşteri seç'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Der');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Derya Şahin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nakit'));
    await tester.pump();
    await tester.tap(find.textContaining('al ve çeki oluştur'));
    await tester.pumpAndSettle();

    final post = h.api.to('POST', listPath).single;
    expect(post.header('Idempotency-Key'), isNotEmpty);
    expect(post.body, {
      'branchId': branchId,
      'amount': {'amountMinor': 100000, 'currency': 'TRY'},
      'validityDays': 365,
      'paymentMethod': 'Cash',
      'purchaserCustomerId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b13',
    });
    expect(find.textContaining('C2XW-T5RB'), findsOneWidget);
    expect(h.api.to('GET', listPath), hasLength(2));
  });
}

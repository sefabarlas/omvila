import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/appointment_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/package_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-05 (paketler), dilim-10 (Paketler, PaketlerBos,
// PaketOlustur): package.manage veya package.sell ile Menü satırı;
// oluşturma ve düzenleme yalnız package.manage; içerik 1–10 hizmet, seans
// 1–100; düzenleme If-Match ile; satış primi boşsa null.
void main() {
  const listPath = '/api/v1/manage/packages';

  Map<String, Object?> without(String permission) => {
    ...ownerSessionJson,
    'permissions': [
      for (final p in ownerSessionJson['permissions']! as List<Object?>)
        if (p != permission) p,
    ],
  };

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
          ..reply('GET', listPath, list ?? packageListJson())
          ..reply('GET', '/api/v1/manage/services', servicesJson())
          ..reply('GET', '/api/v1/manage/service-categories', {
            'items': <Object?>[],
          });
        setup?.call(api);
      },
    );
    await tester.scrollUntilVisible(
      find.text('Paketler'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Paketler'));
    await tester.pumpAndSettle();
    return h;
  }

  test('geçerlilik', () {
    expect(validityLabel(90), '3 ay');
    expect(validityLabel(45), '45 gün');
  });

  testWidgets('personelde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Paketler'), findsNothing);
  });

  testWidgets('liste: üst kartlar, tanımlar, satışta rozeti', (tester) async {
    final h = await open(tester);
    expect(
      h.api.to('GET', listPath).single.options.queryParameters['branchId'],
      branchId,
    );
    expect(find.text('3 paket tanımı · Kadıköy'), findsOneWidget);
    expect(find.text('kalan 182 seans'), findsOneWidget);
    expect(find.text('30 gün içinde bitiyor'), findsOneWidget);
    expect(find.text('5 seans · 3 ay · 18 aktif'), findsOneWidget);
    expect(find.text('Satışta'), findsNWidgets(2));
    expect(find.text('Satışta değil'), findsOneWidget);
  });

  testWidgets('boş: Paket oluştur', (tester) async {
    await open(tester, list: packageListJson(items: const []));
    expect(find.text('Henüz paket tanımı yok'), findsOneWidget);
    expect(find.text('Paket oluştur'), findsOneWidget);
  });

  testWidgets('yalnız package.sell: oluşturma yok', (tester) async {
    await open(tester, session: without('package.manage'));
    expect(find.byTooltip('Paket oluştur'), findsNothing);
    await tester.tap(find.text('Fön paketi'));
    await tester.pumpAndSettle();
    expect(find.text('Paketi düzenle'), findsNothing);
  });

  testWidgets('Paket oluştur: denetim, gövde, liste tazelenir', (tester) async {
    final h = await open(
      tester,
      setup: (api) => api.reply('POST', listPath, packageJson(), status: 201),
    );
    await tester.tap(find.byTooltip('Paket oluştur'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paketi oluştur'));
    await tester.pumpAndSettle();
    expect(find.text('Paket adı 2–80 karakter olmalı.'), findsOneWidget);
    expect(
      find.text('En az bir hizmet ekleyin; her birinde 1–100 seans.'),
      findsOneWidget,
    );
    expect(h.api.to('POST', listPath), isEmpty);

    await tester.enterText(find.byType(TextField).at(0), 'Fön · 6 seans');
    await tester.enterText(find.byType(TextField).at(1), '1.700');
    await tester.tap(find.text('Hizmet ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fön').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(2), '6');
    await tester.tap(find.text('3 ay'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('6 ay').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Başka müşteriye devredilebilir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Paketi oluştur'));
    await tester.pumpAndSettle();

    final post = h.api.to('POST', listPath).single;
    expect(post.options.headers['Idempotency-Key'], isNotEmpty);
    expect(post.body, {
      'name': 'Fön · 6 seans',
      'price': {'amountMinor': 170000, 'currency': 'TRY'},
      'items': [
        {'serviceId': fonId, 'sessionCount': 6},
      ],
      'validityDays': 180,
      'saleCommissionPercent': null,
      'isAvailableAllBranches': true,
      'isActive': true,
      'isTransferable': true,
    });
    expect(find.text('Paket oluşturuldu'), findsOneWidget);
    expect(h.api.to('GET', listPath), hasLength(2));
  });

  testWidgets('düzenle: If-Match, satıştan kaldır', (tester) async {
    final h = await open(
      tester,
      setup: (api) =>
          api.reply('PUT', '$listPath/$fonPackageId', packageJson()),
    );
    await tester.tap(find.text('Fön paketi'));
    await tester.pumpAndSettle();
    expect(find.text('Paketi düzenle'), findsOneWidget);
    await tester.tap(find.text('Satışta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    final put = h.api.to('PUT', '$listPath/$fonPackageId').single;
    expect(put.options.headers['If-Match'], 'p1');
    final body = put.body! as Map<String, Object?>;
    expect(body['isActive'], false);
    expect(body['price'], {'amountMinor': 100000, 'currency': 'TRY'});
  });

  test('geçerlilik sonu', () {
    expect(untilLabel('2027-02-20'), "20 Şubat 2027'ye kadar");
    expect(untilLabel('2030-01-05'), "5 Ocak 2030'a kadar");
    expect(untilLabel('2026-12-01'), "1 Aralık 2026'ya kadar");
  });

  testWidgets('paket sat: müşteri, paket, personel, yöntem; gövde', (
    tester,
  ) async {
    const customerId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b13';
    const sellPath = '/api/v1/manage/customers/$customerId/packages';
    final h = await open(
      tester,
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/staff', staffJson())
        ..reply('GET', '/api/v1/manage/customers', customersJson())
        ..reply(
          'POST',
          sellPath,
          (fonPackagePageJson()['items']! as List).single,
          status: 201,
        ),
    );
    await tester.tap(find.text('Müşteriye paket sat'));
    await tester.pumpAndSettle();
    final button = find.widgetWithText(OmvilaButon, 'Paketi tanımla');
    expect(tester.widget<OmvilaButon>(button).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'Der');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Derya Şahin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Seçin').first);
    await tester.pumpAndSettle();
    expect(find.text('Keratin bakım'), findsNothing);
    await tester.tap(find.text('Fön paketi · 10'));
    await tester.pumpAndSettle();
    expect(find.text('10 × Fön'), findsOneWidget);
    expect(find.text("24 Mayıs 2027'ye kadar"), findsOneWidget);
    expect(find.text('Değiştir'), findsOneWidget);
    await tester.tap(find.text('Seçin'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Can Yücel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nakit'));
    await tester.pump();
    expect(find.textContaining('1.800'), findsWidgets);
    await tester.tap(find.textContaining('al ve paketi tanımla'));
    await tester.pumpAndSettle();

    final post = h.api.to('POST', sellPath).single;
    expect(post.header('Idempotency-Key'), isNotEmpty);
    expect(post.body, {
      'packageId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fc002',
      'branchId': branchId,
      'soldByStaffId': canId,
      'paymentMethod': 'Cash',
    });
    expect(h.api.to('GET', listPath), hasLength(2));
  });
}

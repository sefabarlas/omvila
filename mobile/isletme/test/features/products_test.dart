import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/product_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-11 (ürün satışı ve stok), OMVILA İşletme: Menü › Ürünler
// (`payment.collect`, `stock.manage` veya `product.manage`); süzgeç ve arama
// sunucuya gider; stok hareketi, sayım (yalnız sayılan satırlar), ürün ekle,
// randevusuz satış ve Kasa'dan ürün iadesi panelle aynı gövdeyle gider.
void main() {
  const listPath = '/api/v1/manage/products';
  final detailPath = '/api/v1/manage/products/${productId(2)}';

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
          ..reply('GET', listPath, page ?? productPageJson())
          ..reply('GET', detailPath, productDetailJson())
          ..reply('GET', '/api/v1/manage/staff', {'items': <Object?>[]});
        setup?.call(api);
      },
    );
    await tester.scrollUntilVisible(
      find.text('Ürünler'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Ürünler'));
    await tester.pumpAndSettle();
    return h;
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  test('adet, fark ve satır yardımcıları', () {
    expect(units(-1), '−1 adet');
    expect(signed(6), '+6');
    expect(signed(-2), '−2');
    final p = ProductSummary.fromJson(productsJson().first);
    var lines = addLine(const [], p);
    lines = addLine(lines, p);
    expect(lines.single.quantity, 2);
    expect(linesTotalMinor(lines), 84000);
    expect(setQuantity(lines, p.id, 500).single.quantity, maxLineQuantity);
  });

  testWidgets('personelde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Ürünler'), findsNothing);
  });

  testWidgets('liste: bloklar, rozetler, süzgeç ve arama', (tester) async {
    final h = await open(tester);
    expect(
      h.api
          .to('GET', listPath)
          .single
          .options
          .queryParameters['filter']
          .toString(),
      'All',
    );
    expect(find.text('46 adet'), findsOneWidget);
    expect(find.text('Azaldı'), findsWidgets);
    expect(find.text('Tükendi'), findsWidgets);

    await tester.tap(find.text('Azalan · 3'));
    await tester.pumpAndSettle();
    expect(
      h.api
          .to('GET', listPath)
          .last
          .options
          .queryParameters['filter']
          .toString(),
      'Low',
    );

    await tester.enterText(find.byType(TextField), '8680001234574');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(
      h.api.to('GET', listPath).last.options.queryParameters['q'],
      '8680001234574',
    );
  });

  testWidgets('boş hâl: Ürün ekle', (tester) async {
    await open(tester, page: productPageJson(items: const []));
    expect(find.text('Henüz ürün yok'), findsOneWidget);
    expect(find.text('Ürün sat'), findsNothing);
  });

  testWidgets('stoktan düş: Fire ve adet gider', (tester) async {
    final h = await open(
      tester,
      setup: (api) =>
          api.reply('POST', '$detailPath/stock-movements', productDetailJson()),
    );
    await tapVisible(tester, find.text('Nem maskesi 200 ml'));
    expect(find.text('Satış · randevuda'), findsOneWidget);
    expect(find.text('Giriş · Tedarikçi teslimatı'), findsOneWidget);

    await tester.tap(find.text('Stoktan düş'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fire'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '2');
    await tester.pumpAndSettle();
    expect(find.text('2 → 0 adet'), findsOneWidget);
    await tapVisible(
      tester,
      find.widgetWithText(OmvilaButon, 'Stoktan düş').last,
    );
    final post = h.api.to('POST', '$detailPath/stock-movements').single;
    expect(post.body, {
      'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
      'kind': 'Damaged',
      'quantity': 2,
      'note': null,
    });
    expect(post.options.headers['Idempotency-Key'], isNotEmpty);
  });

  testWidgets('ürün ekle: eksik alan, sonra gövde', (tester) async {
    final h = await open(
      tester,
      setup: (api) => api.reply('POST', listPath, productDetailJson()),
    );
    await tester.tap(find.byTooltip('Ürün ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ürünü ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Ürün adını yazın.'), findsOneWidget);
    expect(find.text('Fiyatı yazın: 420'), findsOneWidget);
    expect(h.api.to('POST', listPath), isEmpty);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Onarıcı şampuan 250 ml');
    await tester.enterText(fields.at(3), '420');
    await tester.enterText(fields.at(6), '12');
    await tester.tap(find.text('Ürünü ekle'));
    await tester.pumpAndSettle();
    expect(h.api.to('POST', listPath).single.body, {
      'name': 'Onarıcı şampuan 250 ml',
      'manufacturer': null,
      'barcode': null,
      'price': {'amountMinor': 42000, 'currency': 'TRY'},
      'saleCommissionPercent': null,
      'lowStockThreshold': 3,
      'initialStock': {
        'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
        'quantity': 12,
      },
    });
  });

  testWidgets('stok sayımı: yalnız sayılan satırlar gider', (tester) async {
    final h = await open(
      tester,
      setup: (api) => api.reply('POST', '/api/v1/manage/stock-counts', {
        'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fe601',
        'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
        'countedUtc': '2026-11-25T09:10:00Z',
        'lines': [
          {
            'productId': productId(4),
            'productName': 'Isı koruyucu sprey 150 ml',
            'expectedQuantity': 11,
            'countedQuantity': 10,
            'delta': -1,
          },
        ],
      }),
    );
    await tester.tap(find.byTooltip('Stok sayımı'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '15');
    await tester.enterText(fields.at(3), '10');
    await tester.pumpAndSettle();
    expect(find.text('2 / 7'), findsOneWidget);
    expect(find.text('1 ürün'), findsOneWidget);
    await tester.tap(find.text('Sayımı kaydet'));
    await tester.pumpAndSettle();
    expect(h.api.to('POST', '/api/v1/manage/stock-counts').single.body, {
      'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
      'note': null,
      'lines': [
        {'productId': productId(1), 'countedQuantity': 15},
        {'productId': productId(4), 'countedQuantity': 10},
      ],
    });
    expect(find.textContaining('1 ürüne sayım düzeltmesi'), findsOneWidget);
  });

  testWidgets('ürün sat: aramayla ekle, adet, tahsilat', (tester) async {
    final h = await open(
      tester,
      setup: (api) =>
          api.reply('POST', '/api/v1/manage/product-sales', productSaleJson()),
    );
    await tester.tap(find.text('Ürün sat'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), 'şampuan');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Onarıcı şampuan 250 ml').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Onarıcı şampuan 250 ml adedini artır'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kart'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('840 ₺ al ve satışı kaydet'));
    await tester.pumpAndSettle();
    final post = h.api.to('POST', '/api/v1/manage/product-sales').single;
    expect(post.body, {
      'branchId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
      'customerId': null,
      'sellerStaffId': null,
      'lines': [
        {'productId': productId(1), 'quantity': 2},
      ],
      'payments': [
        {
          'method': 'Card',
          'amount': {'amountMinor': 84000, 'currency': 'TRY'},
        },
      ],
    });
  });

  testWidgets('Kasa: ürün satırından iade; If-Match ve neden gider', (
    tester,
  ) async {
    const salePath = '/api/v1/manage/product-sales/$productSaleId';
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', '/api/v1/manage/cash', cashDayWithProductJson())
        ..reply('GET', salePath, productSaleJson())
        ..reply('GET', '/api/v1/manage/products/${productId(1)}', {
          ...productDetailJson(),
          ...productsJson().first,
        })
        ..reply('POST', '$salePath/returns', productSaleJson(returned: 1)),
    );
    await tapCentered(tester, find.text('Kasa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('El kremi 75 ml ×2'));
    await tester.pumpAndSettle();
    expect(find.text('Ürün iadesi'), findsOneWidget);
    expect(find.text('15 → 16 adet'), findsOneWidget);
    await tapVisible(tester, find.text('420\u00a0₺ iadeyi kaydet'));
    expect(find.text('İade nedenini yazın.'), findsOneWidget);
    expect(h.api.to('POST', '$salePath/returns'), isEmpty);

    await tester.enterText(find.byType(TextField).last, 'Saçına uymadı');
    await tapVisible(tester, find.text('420\u00a0₺ iadeyi kaydet'));
    final post = h.api.to('POST', '$salePath/returns').single;
    expect(post.options.headers['If-Match'], 'W/"1"');
    expect(post.body, {
      'lines': [
        {'lineId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fe701', 'quantity': 1},
      ],
      'restock': true,
      'reason': 'Saçına uymadı',
    });
  });
}

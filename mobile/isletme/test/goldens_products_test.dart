import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/presentation/checkout_sheet.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/cash/data/cash_repository.dart';
import 'package:omvila_isletme/features/cash/presentation/cash_screen.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/features/notifications/data/notification_repository.dart';
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/features/products/presentation/product_detail_screen.dart';
import 'package:omvila_isletme/features/products/presentation/product_edit_screen.dart';
import 'package:omvila_isletme/features/products/presentation/product_return_sheet.dart';
import 'package:omvila_isletme/features/products/presentation/product_sell_screen.dart';
import 'package:omvila_isletme/features/products/presentation/products_screen.dart';
import 'package:omvila_isletme/features/products/presentation/stock_count_screen.dart';
import 'package:omvila_isletme/features/products/presentation/stock_movement_sheet.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import 'helpers/appointment_fixtures.dart';
import 'helpers/fixtures.dart';
import 'helpers/product_fixtures.dart';
import 'helpers/screen_golden.dart';

// Kural: dilim-11 (ürün satışı ve stok) — OMVILA İşletme ürün ekranları açık/
// koyu ve 1.3× yazı ölçeğinde golden (design/ekranlar/isletme-uygulamasi/
// Urunler, UrunDetay, UrunEkle, StokHareketi, StokDus, StokSayimi, UrunSat,
// OdemeAlUrun, KasaUrun, UrunIade ile karşılaştırma).
void main() {
  final clock = FixedClock.parse('2026-11-25T09:10:00Z');
  final branch = BranchRef(id: branchId, name: 'Kadıköy');

  List<Override> base() => [
    clockProvider.overrideWithValue(clock),
    authControllerProvider.overrideWith(
      () => FixedAuth(session(ownerSessionJson)),
    ),
    unreadNotificationCountProvider.overrideWith((ref) => 3),
    staffProvider.overrideWith(
      (ref, b) => [
        for (final s in staffJson()['items']! as List)
          StaffSummary.fromJson(s as Map<String, Object?>),
      ],
    ),
  ];

  Widget sheet(BuildContext context, Widget child) {
    final r = context.omvilaRenkler;
    return ColoredBox(
      color: r.ustKatman,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: r.zeminYukseltilmis,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(OmvilaKose.koseXl),
            ),
          ),
          child: SheetBody(child: child),
        ),
      ),
    );
  }

  ProductDetail detail() => ProductDetail.fromJson(productDetailJson());
  ProductSummary summary(int i) => ProductSummary.fromJson(productsJson()[i]);

  screenGoldenTest(
    'Ürünler',
    fileName: 'urunler',
    overrides: [
      ...base(),
      productsProvider.overrideWith(
        (ref, q) => ProductPage.fromJson(productPageJson()),
      ),
    ],
    builder: (_) => const ProductsScreen(),
  );

  screenGoldenTest(
    'Ürünler boş',
    fileName: 'urunler_bos',
    overrides: [
      ...base(),
      productsProvider.overrideWith(
        (ref, q) => ProductPage.fromJson(productPageJson(items: const [])),
      ),
    ],
    builder: (_) => const ProductsScreen(),
  );

  screenGoldenTest(
    'Ürün ayrıntısı',
    fileName: 'urun_detay',
    overrides: [...base(), productProvider.overrideWith((ref, k) => detail())],
    builder: (_) =>
        ProductDetailScreen(branch: branch, productId: productId(2)),
  );

  screenGoldenTest(
    'Ürün ekle',
    fileName: 'urun_ekle',
    overrides: base(),
    builder: (_) => ProductEditScreen(branch: branch),
  );

  screenGoldenTest(
    'Stok girişi',
    fileName: 'stok_hareketi',
    overrides: base(),
    builder: (context) => sheet(
      context,
      StockMovementSheet(product: detail(), branch: branch, inbound: true),
    ),
  );

  screenGoldenTest(
    'Stoktan düş',
    fileName: 'stok_dus',
    overrides: base(),
    builder: (context) => sheet(
      context,
      StockMovementSheet(product: detail(), branch: branch, inbound: false),
    ),
  );

  screenGoldenTest(
    'Stok sayımı',
    fileName: 'stok_sayimi',
    overrides: [
      ...base(),
      countProductsProvider.overrideWith(
        (ref, b) => (
          [for (var i = 0; i < 7; i++) summary(i)],
          ProductListSummary.fromJson(
            productPageJson()['summary']! as Map<String, Object?>,
          ),
        ),
      ),
    ],
    builder: (_) => StockCountScreen(branch: branch),
  );

  screenGoldenTest(
    'Ürün sat',
    fileName: 'urun_sat',
    overrides: base(),
    builder: (_) => ProductSellScreen(
      branch: branch,
      customer: CustomerSummary.fromJson(
        (customersJson()['items']! as List).first as Map<String, Object?>,
      ),
      initialLines: [ProductLine(summary(0), 2), ProductLine(summary(2), 1)],
    ),
  );

  screenGoldenTest(
    'Ödeme al: ürün',
    fileName: 'odeme_al_urun',
    overrides: base(),
    builder: (context) => sheet(
      context,
      CheckoutSheet(
        appointment: AppointmentDetail.fromJson(checkedInJson()),
        initialProducts: [ProductLine(summary(0), 1)],
      ),
    ),
  );

  screenGoldenTest(
    'Kasa: ürün satışı',
    fileName: 'kasa_urun',
    overrides: [
      ...base(),
      cashDayProvider.overrideWith(
        (ref, key) => CashDay.fromJson(cashDayWithProductJson()),
      ),
    ],
    builder: (_) => const CashScreen(),
  );

  screenGoldenTest(
    'Ürün iadesi',
    fileName: 'urun_iade',
    overrides: [
      ...base(),
      productSaleProvider.overrideWith(
        (ref, id) => ProductSaleDetail.fromJson(productSaleJson()),
      ),
      productProvider.overrideWith(
        (ref, k) => ProductDetail.fromJson({
          ...productDetailJson(),
          ...productsJson()[0],
        }),
      ),
    ],
    builder: (context) =>
        sheet(context, const ProductReturnSheet(productSaleId: productSaleId)),
  );
}

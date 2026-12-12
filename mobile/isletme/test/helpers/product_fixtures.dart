// Ürünler (Urunler, UrunDetay, StokSayimi, UrunSat, UrunIade) test verisi;
// sözleşme örneğiyle aynı biçimde (gerçek kişi yok).
import 'appointment_fixtures.dart';
import 'cash_fixtures.dart';

Map<String, Object?> _money(int minor) => {
  'amountMinor': minor,
  'currency': 'TRY',
};

/// Ürün kimliği ("…e001").
String productId(int n) =>
    '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fe${n.toString().padLeft(3, '0')}';

/// Satış kimliği.
const productSaleId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fe901';

Map<String, Object?> productJson(
  int n,
  String name, {
  String? manufacturer = 'Saflora',
  String? barcode,
  int priceMinor = 42000,
  int stock = 15,
  String status = 'InStock',
  bool isActive = true,
  int sold = 4,
  num? percent,
}) => {
  'id': productId(n),
  'name': name,
  'manufacturer': manufacturer,
  'barcode': barcode,
  'price': _money(priceMinor),
  'saleCommissionPercent': percent,
  'lowStockThreshold': 3,
  'isActive': isActive,
  'stockQuantity': stock,
  'stockStatus': status,
  'soldThisMonthQuantity': sold,
  'version': 'W/"1"',
};

/// Kadıköy'deki yedi ürün (biri azalan, biri tükenen).
List<Map<String, Object?>> productsJson() => [
  productJson(1, 'Onarıcı şampuan 250 ml', barcode: '8680001234567'),
  productJson(
    2,
    'Nem maskesi 200 ml',
    manufacturer: 'Lumen',
    barcode: '8680001234574',
    priceMinor: 56000,
    stock: 2,
    status: 'Low',
    sold: 6,
  ),
  productJson(
    3,
    'Argan bakım yağı 100 ml',
    priceMinor: 69000,
    stock: 0,
    status: 'Out',
  ),
  productJson(
    4,
    'Isı koruyucu sprey 150 ml',
    manufacturer: 'Lumen',
    priceMinor: 38000,
    stock: 11,
  ),
  productJson(
    5,
    'Mor şampuan 300 ml',
    manufacturer: 'Lumen',
    priceMinor: 45000,
    stock: 3,
    status: 'Low',
  ),
  productJson(6, 'Kıvırcık şekillendirici krem', priceMinor: 34000, stock: 8),
  productJson(
    7,
    'El kremi 75 ml',
    manufacturer: 'Ardıç',
    priceMinor: 14990,
    stock: 24,
  ),
];

Map<String, Object?> productPageJson({List<Map<String, Object?>>? items}) => {
  'items': items ?? productsJson(),
  'nextCursor': null,
  'summary': items == null
      ? {
          'activeCount': 8,
          'stockQuantity': 69,
          'soldThisMonthQuantity': 46,
          'soldThisMonthAmount': _money(1762880),
          'lowStockCount': 3,
          'outOfStockCount': 1,
          'lastCountedUtc': '2026-11-22T15:00:00Z',
          'lastCountedByName': 'Defne Kaya',
        }
      : {
          'activeCount': 0,
          'stockQuantity': 0,
          'soldThisMonthQuantity': 0,
          'soldThisMonthAmount': _money(0),
          'lowStockCount': 0,
          'outOfStockCount': 0,
          'lastCountedUtc': null,
          'lastCountedByName': null,
        },
};

Map<String, Object?> productDetailJson() => {
  ...productsJson()[1],
  'branchId': branchId,
  'movements': [
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fe801',
      'kind': 'Sold',
      'delta': -1,
      'occurredUtc': '2026-11-25T09:05:00Z',
      'byName': 'Defne Kaya',
      'productSaleId': productSaleId,
      'isWalkInSale': false,
    },
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fe802',
      'kind': 'Counted',
      'delta': -1,
      'occurredUtc': '2026-11-22T15:00:00Z',
      'byName': 'Defne Kaya',
    },
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fe803',
      'kind': 'Received',
      'delta': 6,
      'occurredUtc': '2026-11-18T08:00:00Z',
      'byName': 'Defne Kaya',
      'note': 'Tedarikçi teslimatı',
    },
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fe804',
      'kind': 'Sold',
      'delta': -2,
      'occurredUtc': '2026-11-12T11:00:00Z',
      'byName': 'Mert Demir',
      'isWalkInSale': true,
    },
  ],
};

/// Selin Öztürk'ün randevusunda bir şampuan (Kart).
Map<String, Object?> productSaleJson({int returned = 0}) => {
  'id': productSaleId,
  'branchId': branchId,
  'customer': {
    'brandCustomerId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5b01',
    'fullName': 'Selin Öztürk',
  },
  'appointmentId': null,
  'sellerStaffId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5c01',
  'sellerName': 'Alya Kaya',
  'soldUtc': '2026-11-25T09:05:00Z',
  'soldByName': 'Defne Kaya',
  'total': _money(42000),
  'returnedAmount': null,
  'status': returned > 0 ? 'Returned' : 'Recorded',
  'lines': [
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fe701',
      'productId': productId(1),
      'name': 'Onarıcı şampuan 250 ml',
      'unitPrice': _money(42000),
      'quantity': 1,
      'returnedQuantity': returned,
      'lineTotal': _money(42000),
    },
  ],
  'payments': [
    {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6a91',
      'branchId': branchId,
      'method': 'Card',
      'amount': _money(42000),
      'isDeposit': false,
      'status': 'Recorded',
      'paidUtc': '2026-11-25T09:05:00Z',
      'purpose': 'ProductSale',
      'productSaleId': productSaleId,
      'productSummary': 'Onarıcı şampuan ×1',
    },
  ],
  'returns': <Object?>[],
  'version': 'W/"1"',
};

/// Kasa: başta bir randevusuz ürün satışı (KasaUrun).
Map<String, Object?> cashDayWithProductJson() {
  final day = cashDayJson();
  final payments = day['payments']! as List;
  return {
    ...day,
    'payments': [
      {
        'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6a90',
        'branchId': branchId,
        'method': 'Cash',
        'amount': _money(29980),
        'isDeposit': false,
        'status': 'Recorded',
        'paidUtc': '2026-11-25T09:40:00Z',
        'collectedByName': 'Defne Kaya',
        'purpose': 'ProductSale',
        'productSaleId': productSaleId,
        'productSummary': 'El kremi 75 ml ×2',
        'productAmount': _money(29980),
      },
      ...payments,
    ],
  };
}

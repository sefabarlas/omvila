import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

// Ürün değerleri uygulamaya gelmediği için tek yerde (sureler-ve-ayarlar.md
// § Ürün satışı ve stok; panelle aynı: web/salon-panel/src/features/products/
// labels.ts).

/// `ProductDefaultLowStockThreshold`: "Azalma eşiği"nin başlangıç değeri.
const defaultLowStockThreshold = 3;

/// `ProductMaxMovementQuantity`: stok hareketi ve başlangıç stoku üst sınırı.
const maxMovementQuantity = 9999;

/// `ProductMaxLineQuantity`: bir satış satırında en çok adet.
const maxLineQuantity = 99;

/// Ürünler süzgeci.
enum ProductFilter {
  /// "Tümü".
  all(ProductListFilter.all, 'Tümü'),

  /// "Azalan".
  low(ProductListFilter.low, 'Azalan'),

  /// "Tükendi".
  out(ProductListFilter.out_, 'Tükendi'),

  /// "Arşiv".
  archived(ProductListFilter.archived, 'Arşiv');

  new(this.value, this.label);

  /// Sorgu değeri.
  final ProductListFilter value;

  /// Çip metni.
  final String label;
}

/// Şube, süzgeç ve arama.
typedef ProductQuery = ({String branchId, ProductFilter filter, String q});

/// Ürünler (`payment.collect`, `stock.manage` veya `product.manage`): şube
/// stoğuyla ilk sayfa ve dört blok.
final FutureProviderFamily<ProductPage, ProductQuery> productsProvider =
    FutureProvider.autoDispose.family<ProductPage, ProductQuery>(
      (ref, query) => _call(
        () => ref
            .watch(apiProvider)
            .getManageSalesApi()
            .manageListProducts(
              branchId: query.branchId,
              filter: query.filter.value,
              q: query.q.isEmpty ? null : query.q,
            ),
      ),
    );

/// Şube ve ürün.
typedef ProductKey = ({String branchId, String productId});

/// Ürün ayrıntısı: şube stoğu ve son hareketler.
final FutureProviderFamily<ProductDetail, ProductKey> productProvider =
    FutureProvider.autoDispose.family<ProductDetail, ProductKey>(
      (ref, key) => _call(
        () => ref
            .watch(apiProvider)
            .getManageSalesApi()
            .manageGetProduct(branchId: key.branchId, productId: key.productId),
      ),
    );

/// Ürün satışı (iade penceresi).
final FutureProviderFamily<ProductSaleDetail, String> productSaleProvider =
    FutureProvider.autoDispose.family<ProductSaleDetail, String>(
      (ref, id) => _call(
        () => ref
            .watch(apiProvider)
            .getManageSalesApi()
            .manageGetProductSale(productSaleId: id),
      ),
    );

/// Ürün işlemleri; her biri sunucunun döndürdüğünü verir.
class ProductActions {
  /// İşlemler.
  const new(this._api);

  final OmvilaApi _api;

  ManageSalesApi get _sales => _api.getManageSalesApi();

  /// "Ürünü ekle" (`product.manage`).
  Future<ProductDetail> create(
    ProductCreateRequest body, {
    required String idempotencyKey,
  }) => _call(
    () => _sales.manageCreateProduct(
      idempotencyKey: idempotencyKey,
      productCreateRequest: body,
    ),
  );

  /// Düzenle, arşivle, arşivden çıkar (`product.manage`; If-Match).
  Future<ProductDetail> update(
    ({String id, String version}) product,
    String branchId,
    ProductUpdateRequest body,
  ) => _call(
    () => _sales.manageUpdateProduct(
      ifMatch: product.version,
      branchId: branchId,
      productId: product.id,
      productUpdateRequest: body,
    ),
  );

  /// Stok girişi veya çıkışı (`stock.manage`).
  Future<ProductDetail> move(
    String productId,
    StockMovementRequest body, {
    required String idempotencyKey,
  }) => _call(
    () => _sales.manageRecordStockMovement(
      idempotencyKey: idempotencyKey,
      productId: productId,
      stockMovementRequest: body,
    ),
  );

  /// "Sayımı kaydet" (`stock.manage`).
  Future<StockCountResult> count(
    StockCountRequest body, {
    required String idempotencyKey,
  }) => _call(
    () => _sales.manageRecordStockCount(
      idempotencyKey: idempotencyKey,
      stockCountRequest: body,
    ),
  );

  /// Randevusuz "Ürün sat" (`payment.collect`).
  Future<ProductSaleDetail> sell(
    ProductSaleRequest body, {
    required String idempotencyKey,
  }) => _call(
    () => _sales.manageSellProducts(
      idempotencyKey: idempotencyKey,
      productSaleRequest: body,
    ),
  );

  /// "Ürün iadesi" (`payment.collect`; If-Match).
  Future<ProductSaleDetail> returnProducts(
    ProductSaleDetail sale,
    ProductReturnRequest body,
  ) => _call(
    () => _sales.manageReturnProducts(
      ifMatch: sale.version,
      productSaleId: sale.id,
      productReturnRequest: body,
    ),
  );
}

/// İşlemler.
final Provider<ProductActions> productActionsProvider = Provider(
  (ref) => ProductActions(ref.watch(apiProvider)),
);

/// Ürünler sayfasını görme izni (panelle aynı).
bool canViewProducts(bool Function(String) can) =>
    can('payment.collect') || can('stock.manage') || can('product.manage');

/// Süzgeç çipi: Azalan ve Tükendi yanında sayı (bloklardan).
String filterLabel(ProductFilter f, ProductListSummary? s) {
  final n = switch (f) {
    ProductFilter.low => s?.lowStockCount ?? 0,
    ProductFilter.out => s?.outOfStockCount ?? 0,
    _ => 0,
  };
  return n > 0 ? '${f.label} · $n' : f.label;
}

/// "15 adet", eksi stok olduğu gibi ("−1 adet").
String units(int quantity) =>
    '${quantity < 0 ? '−' : ''}${quantity.abs()} adet';

/// Hareket farkı: "+6", "−1".
String signed(int delta) => delta > 0 ? '+$delta' : '−${delta.abs()}';

/// Hareket satırının başlığı (UrunDetay "Son hareketler").
String movementTitle(ProductStockMovementView m) {
  final base = switch (m.kind) {
    ProductStockMovementKind.received => 'Giriş',
    ProductStockMovementKind.sold => 'Satış',
    ProductStockMovementKind.returned => 'İade',
    ProductStockMovementKind.consumed => 'Salonda kullanıldı',
    ProductStockMovementKind.damaged => 'Fire',
    ProductStockMovementKind.counted => 'Sayım düzeltmesi',
    ProductStockMovementKind.unknownDefaultOpenApi => 'Hareket',
  };
  if (m.kind == ProductStockMovementKind.sold ||
      m.kind == ProductStockMovementKind.returned) {
    return '$base · ${(m.isWalkInSale ?? false) ? 'randevusuz' : 'randevuda'}';
  }

  final note = m.note;
  return note == null || note.isEmpty ? base : '$base · $note';
}

/// Satıştaki bir ürün ve adedi (UrunSat, OdemeAlUrun).
class ProductLine {
  /// Satır.
  const new(this.product, this.quantity);

  /// Ürün (katalogdan; fiyat satışta değişmez).
  final ProductSummary product;

  /// Adet (1–[maxLineQuantity]).
  final int quantity;

  /// Satır tutarı (kuruş).
  int get totalMinor => product.price.amountMinor * quantity;

  /// Sunucuya giden satır.
  ProductLineRequest get request =>
      ProductLineRequest(productId: product.id, quantity: quantity);
}

/// Satırların toplamı (kuruş).
int linesTotalMinor(List<ProductLine> lines) =>
    lines.fold(0, (sum, l) => sum + l.totalMinor);

/// Satırı ekler; ürün zaten varsa adedi bir artar.
List<ProductLine> addLine(List<ProductLine> lines, ProductSummary product) =>
    lines.any((l) => l.product.id == product.id)
    ? setQuantity(
        lines,
        product.id,
        lines.firstWhere((l) => l.product.id == product.id).quantity + 1,
      )
    : [...lines, ProductLine(product, 1)];

/// Adedi değiştirir (1–[maxLineQuantity]).
List<ProductLine> setQuantity(
  List<ProductLine> lines,
  String productId,
  int quantity,
) => lines
    .map(
      (l) => l.product.id == productId
          ? ProductLine(l.product, quantity.clamp(1, maxLineQuantity))
          : l,
    )
    .toList();

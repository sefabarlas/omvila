// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductSummaryCWProxy {
  ProductSummary id(String id);

  ProductSummary name(String name);

  ProductSummary manufacturer(String? manufacturer);

  ProductSummary barcode(String? barcode);

  ProductSummary price(Money price);

  ProductSummary saleCommissionPercent(num? saleCommissionPercent);

  ProductSummary lowStockThreshold(int lowStockThreshold);

  ProductSummary isActive(bool isActive);

  ProductSummary stockQuantity(int stockQuantity);

  ProductSummary stockStatus(ProductStockStatus stockStatus);

  ProductSummary soldThisMonthQuantity(int soldThisMonthQuantity);

  ProductSummary version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductSummary call({
    String id,
    String name,
    String? manufacturer,
    String? barcode,
    Money price,
    num? saleCommissionPercent,
    int lowStockThreshold,
    bool isActive,
    int stockQuantity,
    ProductStockStatus stockStatus,
    int soldThisMonthQuantity,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductSummary.copyWith(...)` or call `instanceOfProductSummary.copyWith.fieldName(value)` for a single field.
class _$ProductSummaryCWProxyImpl implements _$ProductSummaryCWProxy {
  const _$ProductSummaryCWProxyImpl(this._value);

  final ProductSummary _value;

  @override
  ProductSummary id(String id) => call(id: id);

  @override
  ProductSummary name(String name) => call(name: name);

  @override
  ProductSummary manufacturer(String? manufacturer) =>
      call(manufacturer: manufacturer);

  @override
  ProductSummary barcode(String? barcode) => call(barcode: barcode);

  @override
  ProductSummary price(Money price) => call(price: price);

  @override
  ProductSummary saleCommissionPercent(num? saleCommissionPercent) =>
      call(saleCommissionPercent: saleCommissionPercent);

  @override
  ProductSummary lowStockThreshold(int lowStockThreshold) =>
      call(lowStockThreshold: lowStockThreshold);

  @override
  ProductSummary isActive(bool isActive) => call(isActive: isActive);

  @override
  ProductSummary stockQuantity(int stockQuantity) =>
      call(stockQuantity: stockQuantity);

  @override
  ProductSummary stockStatus(ProductStockStatus stockStatus) =>
      call(stockStatus: stockStatus);

  @override
  ProductSummary soldThisMonthQuantity(int soldThisMonthQuantity) =>
      call(soldThisMonthQuantity: soldThisMonthQuantity);

  @override
  ProductSummary version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductSummary call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? manufacturer = const $CopyWithPlaceholder(),
    Object? barcode = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? saleCommissionPercent = const $CopyWithPlaceholder(),
    Object? lowStockThreshold = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
    Object? stockQuantity = const $CopyWithPlaceholder(),
    Object? stockStatus = const $CopyWithPlaceholder(),
    Object? soldThisMonthQuantity = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return ProductSummary(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      manufacturer: manufacturer == const $CopyWithPlaceholder()
          ? _value.manufacturer
          // ignore: cast_nullable_to_non_nullable
          : manufacturer as String?,
      barcode: barcode == const $CopyWithPlaceholder()
          ? _value.barcode
          // ignore: cast_nullable_to_non_nullable
          : barcode as String?,
      price: price == const $CopyWithPlaceholder() || price == null
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money,
      saleCommissionPercent:
          saleCommissionPercent == const $CopyWithPlaceholder()
          ? _value.saleCommissionPercent
          // ignore: cast_nullable_to_non_nullable
          : saleCommissionPercent as num?,
      lowStockThreshold:
          lowStockThreshold == const $CopyWithPlaceholder() ||
              lowStockThreshold == null
          ? _value.lowStockThreshold
          // ignore: cast_nullable_to_non_nullable
          : lowStockThreshold as int,
      isActive: isActive == const $CopyWithPlaceholder() || isActive == null
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool,
      stockQuantity:
          stockQuantity == const $CopyWithPlaceholder() || stockQuantity == null
          ? _value.stockQuantity
          // ignore: cast_nullable_to_non_nullable
          : stockQuantity as int,
      stockStatus:
          stockStatus == const $CopyWithPlaceholder() || stockStatus == null
          ? _value.stockStatus
          // ignore: cast_nullable_to_non_nullable
          : stockStatus as ProductStockStatus,
      soldThisMonthQuantity:
          soldThisMonthQuantity == const $CopyWithPlaceholder() ||
              soldThisMonthQuantity == null
          ? _value.soldThisMonthQuantity
          // ignore: cast_nullable_to_non_nullable
          : soldThisMonthQuantity as int,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $ProductSummaryCopyWith on ProductSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductSummary.copyWith(...)` or `instanceOfProductSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductSummaryCWProxy get copyWith => _$ProductSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSummary _$ProductSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProductSummary', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'price',
          'lowStockThreshold',
          'isActive',
          'stockQuantity',
          'stockStatus',
          'soldThisMonthQuantity',
          'version',
        ],
      );
      final val = ProductSummary(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        manufacturer: $checkedConvert('manufacturer', (v) => v as String?),
        barcode: $checkedConvert('barcode', (v) => v as String?),
        price: $checkedConvert(
          'price',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        saleCommissionPercent: $checkedConvert(
          'saleCommissionPercent',
          (v) => v as num?,
        ),
        lowStockThreshold: $checkedConvert(
          'lowStockThreshold',
          (v) => (v as num).toInt(),
        ),
        isActive: $checkedConvert('isActive', (v) => v as bool),
        stockQuantity: $checkedConvert(
          'stockQuantity',
          (v) => (v as num).toInt(),
        ),
        stockStatus: $checkedConvert(
          'stockStatus',
          (v) => $enumDecode(
            _$ProductStockStatusEnumMap,
            v,
            unknownValue: ProductStockStatus.unknownDefaultOpenApi,
          ),
        ),
        soldThisMonthQuantity: $checkedConvert(
          'soldThisMonthQuantity',
          (v) => (v as num).toInt(),
        ),
        version: $checkedConvert('version', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$ProductSummaryToJson(ProductSummary instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'manufacturer': ?instance.manufacturer,
      'barcode': ?instance.barcode,
      'price': instance.price.toJson(),
      'saleCommissionPercent': ?instance.saleCommissionPercent,
      'lowStockThreshold': instance.lowStockThreshold,
      'isActive': instance.isActive,
      'stockQuantity': instance.stockQuantity,
      'stockStatus': _$ProductStockStatusEnumMap[instance.stockStatus]!,
      'soldThisMonthQuantity': instance.soldThisMonthQuantity,
      'version': instance.version,
    };

const _$ProductStockStatusEnumMap = {
  ProductStockStatus.inStock: 'InStock',
  ProductStockStatus.low: 'Low',
  ProductStockStatus.out_: 'Out',
  ProductStockStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductDetailCWProxy {
  ProductDetail id(String id);

  ProductDetail name(String name);

  ProductDetail manufacturer(String? manufacturer);

  ProductDetail barcode(String? barcode);

  ProductDetail price(Money price);

  ProductDetail saleCommissionPercent(num? saleCommissionPercent);

  ProductDetail lowStockThreshold(int lowStockThreshold);

  ProductDetail isActive(bool isActive);

  ProductDetail stockQuantity(int stockQuantity);

  ProductDetail stockStatus(ProductStockStatus stockStatus);

  ProductDetail soldThisMonthQuantity(int soldThisMonthQuantity);

  ProductDetail version(String version);

  ProductDetail branchId(String branchId);

  ProductDetail movements(List<ProductStockMovementView> movements);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductDetail(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductDetail(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductDetail call({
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
    String branchId,
    List<ProductStockMovementView> movements,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductDetail.copyWith(...)` or call `instanceOfProductDetail.copyWith.fieldName(value)` for a single field.
class _$ProductDetailCWProxyImpl implements _$ProductDetailCWProxy {
  const _$ProductDetailCWProxyImpl(this._value);

  final ProductDetail _value;

  @override
  ProductDetail id(String id) => call(id: id);

  @override
  ProductDetail name(String name) => call(name: name);

  @override
  ProductDetail manufacturer(String? manufacturer) =>
      call(manufacturer: manufacturer);

  @override
  ProductDetail barcode(String? barcode) => call(barcode: barcode);

  @override
  ProductDetail price(Money price) => call(price: price);

  @override
  ProductDetail saleCommissionPercent(num? saleCommissionPercent) =>
      call(saleCommissionPercent: saleCommissionPercent);

  @override
  ProductDetail lowStockThreshold(int lowStockThreshold) =>
      call(lowStockThreshold: lowStockThreshold);

  @override
  ProductDetail isActive(bool isActive) => call(isActive: isActive);

  @override
  ProductDetail stockQuantity(int stockQuantity) =>
      call(stockQuantity: stockQuantity);

  @override
  ProductDetail stockStatus(ProductStockStatus stockStatus) =>
      call(stockStatus: stockStatus);

  @override
  ProductDetail soldThisMonthQuantity(int soldThisMonthQuantity) =>
      call(soldThisMonthQuantity: soldThisMonthQuantity);

  @override
  ProductDetail version(String version) => call(version: version);

  @override
  ProductDetail branchId(String branchId) => call(branchId: branchId);

  @override
  ProductDetail movements(List<ProductStockMovementView> movements) =>
      call(movements: movements);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductDetail(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductDetail(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductDetail call({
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
    Object? branchId = const $CopyWithPlaceholder(),
    Object? movements = const $CopyWithPlaceholder(),
  }) {
    return ProductDetail(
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
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      movements: movements == const $CopyWithPlaceholder() || movements == null
          ? _value.movements
          // ignore: cast_nullable_to_non_nullable
          : movements as List<ProductStockMovementView>,
    );
  }
}

extension $ProductDetailCopyWith on ProductDetail {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductDetail.copyWith(...)` or `instanceOfProductDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductDetailCWProxy get copyWith => _$ProductDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductDetail _$ProductDetailFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProductDetail', json, ($checkedConvert) {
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
      'branchId',
      'movements',
    ],
  );
  final val = ProductDetail(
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
    stockQuantity: $checkedConvert('stockQuantity', (v) => (v as num).toInt()),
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
    branchId: $checkedConvert('branchId', (v) => v as String),
    movements: $checkedConvert(
      'movements',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProductStockMovementView.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProductDetailToJson(ProductDetail instance) =>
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
      'branchId': instance.branchId,
      'movements': instance.movements.map((e) => e.toJson()).toList(),
    };

const _$ProductStockStatusEnumMap = {
  ProductStockStatus.inStock: 'InStock',
  ProductStockStatus.low: 'Low',
  ProductStockStatus.out_: 'Out',
  ProductStockStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};

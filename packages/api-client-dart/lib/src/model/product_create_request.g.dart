// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_create_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductCreateRequestCWProxy {
  ProductCreateRequest name(String name);

  ProductCreateRequest manufacturer(String? manufacturer);

  ProductCreateRequest barcode(String? barcode);

  ProductCreateRequest price(Money price);

  ProductCreateRequest saleCommissionPercent(num? saleCommissionPercent);

  ProductCreateRequest lowStockThreshold(int? lowStockThreshold);

  ProductCreateRequest initialStock(ProductInitialStock? initialStock);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductCreateRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductCreateRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductCreateRequest call({
    String name,
    String? manufacturer,
    String? barcode,
    Money price,
    num? saleCommissionPercent,
    int? lowStockThreshold,
    ProductInitialStock? initialStock,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductCreateRequest.copyWith(...)` or call `instanceOfProductCreateRequest.copyWith.fieldName(value)` for a single field.
class _$ProductCreateRequestCWProxyImpl
    implements _$ProductCreateRequestCWProxy {
  const _$ProductCreateRequestCWProxyImpl(this._value);

  final ProductCreateRequest _value;

  @override
  ProductCreateRequest name(String name) => call(name: name);

  @override
  ProductCreateRequest manufacturer(String? manufacturer) =>
      call(manufacturer: manufacturer);

  @override
  ProductCreateRequest barcode(String? barcode) => call(barcode: barcode);

  @override
  ProductCreateRequest price(Money price) => call(price: price);

  @override
  ProductCreateRequest saleCommissionPercent(num? saleCommissionPercent) =>
      call(saleCommissionPercent: saleCommissionPercent);

  @override
  ProductCreateRequest lowStockThreshold(int? lowStockThreshold) =>
      call(lowStockThreshold: lowStockThreshold);

  @override
  ProductCreateRequest initialStock(ProductInitialStock? initialStock) =>
      call(initialStock: initialStock);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductCreateRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductCreateRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductCreateRequest call({
    Object? name = const $CopyWithPlaceholder(),
    Object? manufacturer = const $CopyWithPlaceholder(),
    Object? barcode = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? saleCommissionPercent = const $CopyWithPlaceholder(),
    Object? lowStockThreshold = const $CopyWithPlaceholder(),
    Object? initialStock = const $CopyWithPlaceholder(),
  }) {
    return ProductCreateRequest(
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
      lowStockThreshold: lowStockThreshold == const $CopyWithPlaceholder()
          ? _value.lowStockThreshold
          // ignore: cast_nullable_to_non_nullable
          : lowStockThreshold as int?,
      initialStock: initialStock == const $CopyWithPlaceholder()
          ? _value.initialStock
          // ignore: cast_nullable_to_non_nullable
          : initialStock as ProductInitialStock?,
    );
  }
}

extension $ProductCreateRequestCopyWith on ProductCreateRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductCreateRequest.copyWith(...)` or `instanceOfProductCreateRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductCreateRequestCWProxy get copyWith =>
      _$ProductCreateRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductCreateRequest _$ProductCreateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProductCreateRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'price']);
  final val = ProductCreateRequest(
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
      (v) => (v as num?)?.toInt(),
    ),
    initialStock: $checkedConvert(
      'initialStock',
      (v) => v == null
          ? null
          : ProductInitialStock.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$ProductCreateRequestToJson(
  ProductCreateRequest instance,
) => <String, dynamic>{
  'name': instance.name,
  'manufacturer': instance.manufacturer,
  'barcode': instance.barcode,
  'price': instance.price.toJson(),
  'saleCommissionPercent': instance.saleCommissionPercent,
  'lowStockThreshold': instance.lowStockThreshold,
  'initialStock': ?instance.initialStock?.toJson(),
};

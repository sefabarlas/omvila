// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_update_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductUpdateRequestCWProxy {
  ProductUpdateRequest name(String? name);

  ProductUpdateRequest manufacturer(String? manufacturer);

  ProductUpdateRequest barcode(String? barcode);

  ProductUpdateRequest price(Money? price);

  ProductUpdateRequest saleCommissionPercent(num? saleCommissionPercent);

  ProductUpdateRequest lowStockThreshold(int? lowStockThreshold);

  ProductUpdateRequest isActive(bool? isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductUpdateRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductUpdateRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductUpdateRequest call({
    String? name,
    String? manufacturer,
    String? barcode,
    Money? price,
    num? saleCommissionPercent,
    int? lowStockThreshold,
    bool? isActive,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductUpdateRequest.copyWith(...)` or call `instanceOfProductUpdateRequest.copyWith.fieldName(value)` for a single field.
class _$ProductUpdateRequestCWProxyImpl
    implements _$ProductUpdateRequestCWProxy {
  const _$ProductUpdateRequestCWProxyImpl(this._value);

  final ProductUpdateRequest _value;

  @override
  ProductUpdateRequest name(String? name) => call(name: name);

  @override
  ProductUpdateRequest manufacturer(String? manufacturer) =>
      call(manufacturer: manufacturer);

  @override
  ProductUpdateRequest barcode(String? barcode) => call(barcode: barcode);

  @override
  ProductUpdateRequest price(Money? price) => call(price: price);

  @override
  ProductUpdateRequest saleCommissionPercent(num? saleCommissionPercent) =>
      call(saleCommissionPercent: saleCommissionPercent);

  @override
  ProductUpdateRequest lowStockThreshold(int? lowStockThreshold) =>
      call(lowStockThreshold: lowStockThreshold);

  @override
  ProductUpdateRequest isActive(bool? isActive) => call(isActive: isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductUpdateRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductUpdateRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductUpdateRequest call({
    Object? name = const $CopyWithPlaceholder(),
    Object? manufacturer = const $CopyWithPlaceholder(),
    Object? barcode = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? saleCommissionPercent = const $CopyWithPlaceholder(),
    Object? lowStockThreshold = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
  }) {
    return ProductUpdateRequest(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      manufacturer: manufacturer == const $CopyWithPlaceholder()
          ? _value.manufacturer
          // ignore: cast_nullable_to_non_nullable
          : manufacturer as String?,
      barcode: barcode == const $CopyWithPlaceholder()
          ? _value.barcode
          // ignore: cast_nullable_to_non_nullable
          : barcode as String?,
      price: price == const $CopyWithPlaceholder()
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money?,
      saleCommissionPercent:
          saleCommissionPercent == const $CopyWithPlaceholder()
          ? _value.saleCommissionPercent
          // ignore: cast_nullable_to_non_nullable
          : saleCommissionPercent as num?,
      lowStockThreshold: lowStockThreshold == const $CopyWithPlaceholder()
          ? _value.lowStockThreshold
          // ignore: cast_nullable_to_non_nullable
          : lowStockThreshold as int?,
      isActive: isActive == const $CopyWithPlaceholder()
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool?,
    );
  }
}

extension $ProductUpdateRequestCopyWith on ProductUpdateRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductUpdateRequest.copyWith(...)` or `instanceOfProductUpdateRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductUpdateRequestCWProxy get copyWith =>
      _$ProductUpdateRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductUpdateRequest _$ProductUpdateRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProductUpdateRequest', json, ($checkedConvert) {
  final val = ProductUpdateRequest(
    name: $checkedConvert('name', (v) => v as String?),
    manufacturer: $checkedConvert('manufacturer', (v) => v as String?),
    barcode: $checkedConvert('barcode', (v) => v as String?),
    price: $checkedConvert(
      'price',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    saleCommissionPercent: $checkedConvert(
      'saleCommissionPercent',
      (v) => v as num?,
    ),
    lowStockThreshold: $checkedConvert(
      'lowStockThreshold',
      (v) => (v as num?)?.toInt(),
    ),
    isActive: $checkedConvert('isActive', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$ProductUpdateRequestToJson(
  ProductUpdateRequest instance,
) => <String, dynamic>{
  'name': ?instance.name,
  'manufacturer': instance.manufacturer,
  'barcode': instance.barcode,
  'price': ?instance.price?.toJson(),
  'saleCommissionPercent': instance.saleCommissionPercent,
  'lowStockThreshold': ?instance.lowStockThreshold,
  'isActive': ?instance.isActive,
};

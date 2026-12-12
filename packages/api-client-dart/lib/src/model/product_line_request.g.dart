// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_line_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductLineRequestCWProxy {
  ProductLineRequest productId(String productId);

  ProductLineRequest quantity(int quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductLineRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductLineRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductLineRequest call({String productId, int quantity});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductLineRequest.copyWith(...)` or call `instanceOfProductLineRequest.copyWith.fieldName(value)` for a single field.
class _$ProductLineRequestCWProxyImpl implements _$ProductLineRequestCWProxy {
  const _$ProductLineRequestCWProxyImpl(this._value);

  final ProductLineRequest _value;

  @override
  ProductLineRequest productId(String productId) => call(productId: productId);

  @override
  ProductLineRequest quantity(int quantity) => call(quantity: quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductLineRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductLineRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductLineRequest call({
    Object? productId = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
  }) {
    return ProductLineRequest(
      productId: productId == const $CopyWithPlaceholder() || productId == null
          ? _value.productId
          // ignore: cast_nullable_to_non_nullable
          : productId as String,
      quantity: quantity == const $CopyWithPlaceholder() || quantity == null
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int,
    );
  }
}

extension $ProductLineRequestCopyWith on ProductLineRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductLineRequest.copyWith(...)` or `instanceOfProductLineRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductLineRequestCWProxy get copyWith =>
      _$ProductLineRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductLineRequest _$ProductLineRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProductLineRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['productId', 'quantity']);
      final val = ProductLineRequest(
        productId: $checkedConvert('productId', (v) => v as String),
        quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ProductLineRequestToJson(ProductLineRequest instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'quantity': instance.quantity,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_return_line_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductReturnLineRequestCWProxy {
  ProductReturnLineRequest lineId(String lineId);

  ProductReturnLineRequest quantity(int quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductReturnLineRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductReturnLineRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductReturnLineRequest call({String lineId, int quantity});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductReturnLineRequest.copyWith(...)` or call `instanceOfProductReturnLineRequest.copyWith.fieldName(value)` for a single field.
class _$ProductReturnLineRequestCWProxyImpl
    implements _$ProductReturnLineRequestCWProxy {
  const _$ProductReturnLineRequestCWProxyImpl(this._value);

  final ProductReturnLineRequest _value;

  @override
  ProductReturnLineRequest lineId(String lineId) => call(lineId: lineId);

  @override
  ProductReturnLineRequest quantity(int quantity) => call(quantity: quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductReturnLineRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductReturnLineRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductReturnLineRequest call({
    Object? lineId = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
  }) {
    return ProductReturnLineRequest(
      lineId: lineId == const $CopyWithPlaceholder() || lineId == null
          ? _value.lineId
          // ignore: cast_nullable_to_non_nullable
          : lineId as String,
      quantity: quantity == const $CopyWithPlaceholder() || quantity == null
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int,
    );
  }
}

extension $ProductReturnLineRequestCopyWith on ProductReturnLineRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductReturnLineRequest.copyWith(...)` or `instanceOfProductReturnLineRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductReturnLineRequestCWProxy get copyWith =>
      _$ProductReturnLineRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReturnLineRequest _$ProductReturnLineRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProductReturnLineRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['lineId', 'quantity']);
  final val = ProductReturnLineRequest(
    lineId: $checkedConvert('lineId', (v) => v as String),
    quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ProductReturnLineRequestToJson(
  ProductReturnLineRequest instance,
) => <String, dynamic>{
  'lineId': instance.lineId,
  'quantity': instance.quantity,
};

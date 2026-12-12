// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_return_line_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductReturnLineViewCWProxy {
  ProductReturnLineView lineId(String lineId);

  ProductReturnLineView quantity(int quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductReturnLineView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductReturnLineView(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductReturnLineView call({String lineId, int quantity});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductReturnLineView.copyWith(...)` or call `instanceOfProductReturnLineView.copyWith.fieldName(value)` for a single field.
class _$ProductReturnLineViewCWProxyImpl
    implements _$ProductReturnLineViewCWProxy {
  const _$ProductReturnLineViewCWProxyImpl(this._value);

  final ProductReturnLineView _value;

  @override
  ProductReturnLineView lineId(String lineId) => call(lineId: lineId);

  @override
  ProductReturnLineView quantity(int quantity) => call(quantity: quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductReturnLineView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductReturnLineView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductReturnLineView call({
    Object? lineId = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
  }) {
    return ProductReturnLineView(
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

extension $ProductReturnLineViewCopyWith on ProductReturnLineView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductReturnLineView.copyWith(...)` or `instanceOfProductReturnLineView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductReturnLineViewCWProxy get copyWith =>
      _$ProductReturnLineViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReturnLineView _$ProductReturnLineViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProductReturnLineView', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['lineId', 'quantity']);
  final val = ProductReturnLineView(
    lineId: $checkedConvert('lineId', (v) => v as String),
    quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
  );
  return val;
});

Map<String, dynamic> _$ProductReturnLineViewToJson(
  ProductReturnLineView instance,
) => <String, dynamic>{
  'lineId': instance.lineId,
  'quantity': instance.quantity,
};

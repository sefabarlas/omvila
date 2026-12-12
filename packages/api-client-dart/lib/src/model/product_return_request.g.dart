// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_return_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductReturnRequestCWProxy {
  ProductReturnRequest lines(List<ProductReturnLineRequest> lines);

  ProductReturnRequest restock(bool restock);

  ProductReturnRequest reason(String reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductReturnRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductReturnRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductReturnRequest call({
    List<ProductReturnLineRequest> lines,
    bool restock,
    String reason,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductReturnRequest.copyWith(...)` or call `instanceOfProductReturnRequest.copyWith.fieldName(value)` for a single field.
class _$ProductReturnRequestCWProxyImpl
    implements _$ProductReturnRequestCWProxy {
  const _$ProductReturnRequestCWProxyImpl(this._value);

  final ProductReturnRequest _value;

  @override
  ProductReturnRequest lines(List<ProductReturnLineRequest> lines) =>
      call(lines: lines);

  @override
  ProductReturnRequest restock(bool restock) => call(restock: restock);

  @override
  ProductReturnRequest reason(String reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductReturnRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductReturnRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductReturnRequest call({
    Object? lines = const $CopyWithPlaceholder(),
    Object? restock = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return ProductReturnRequest(
      lines: lines == const $CopyWithPlaceholder() || lines == null
          ? _value.lines
          // ignore: cast_nullable_to_non_nullable
          : lines as List<ProductReturnLineRequest>,
      restock: restock == const $CopyWithPlaceholder() || restock == null
          ? _value.restock
          // ignore: cast_nullable_to_non_nullable
          : restock as bool,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $ProductReturnRequestCopyWith on ProductReturnRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductReturnRequest.copyWith(...)` or `instanceOfProductReturnRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductReturnRequestCWProxy get copyWith =>
      _$ProductReturnRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReturnRequest _$ProductReturnRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProductReturnRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['lines', 'restock', 'reason']);
  final val = ProductReturnRequest(
    lines: $checkedConvert(
      'lines',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ProductReturnLineRequest.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    restock: $checkedConvert('restock', (v) => v as bool),
    reason: $checkedConvert('reason', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ProductReturnRequestToJson(
  ProductReturnRequest instance,
) => <String, dynamic>{
  'lines': instance.lines.map((e) => e.toJson()).toList(),
  'restock': instance.restock,
  'reason': instance.reason,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_count_line_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StockCountLineRequestCWProxy {
  StockCountLineRequest productId(String productId);

  StockCountLineRequest countedQuantity(int countedQuantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockCountLineRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockCountLineRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  StockCountLineRequest call({String productId, int countedQuantity});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStockCountLineRequest.copyWith(...)` or call `instanceOfStockCountLineRequest.copyWith.fieldName(value)` for a single field.
class _$StockCountLineRequestCWProxyImpl
    implements _$StockCountLineRequestCWProxy {
  const _$StockCountLineRequestCWProxyImpl(this._value);

  final StockCountLineRequest _value;

  @override
  StockCountLineRequest productId(String productId) =>
      call(productId: productId);

  @override
  StockCountLineRequest countedQuantity(int countedQuantity) =>
      call(countedQuantity: countedQuantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockCountLineRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockCountLineRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StockCountLineRequest call({
    Object? productId = const $CopyWithPlaceholder(),
    Object? countedQuantity = const $CopyWithPlaceholder(),
  }) {
    return StockCountLineRequest(
      productId: productId == const $CopyWithPlaceholder() || productId == null
          ? _value.productId
          // ignore: cast_nullable_to_non_nullable
          : productId as String,
      countedQuantity:
          countedQuantity == const $CopyWithPlaceholder() ||
              countedQuantity == null
          ? _value.countedQuantity
          // ignore: cast_nullable_to_non_nullable
          : countedQuantity as int,
    );
  }
}

extension $StockCountLineRequestCopyWith on StockCountLineRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStockCountLineRequest.copyWith(...)` or `instanceOfStockCountLineRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StockCountLineRequestCWProxy get copyWith =>
      _$StockCountLineRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockCountLineRequest _$StockCountLineRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StockCountLineRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['productId', 'countedQuantity']);
  final val = StockCountLineRequest(
    productId: $checkedConvert('productId', (v) => v as String),
    countedQuantity: $checkedConvert(
      'countedQuantity',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$StockCountLineRequestToJson(
  StockCountLineRequest instance,
) => <String, dynamic>{
  'productId': instance.productId,
  'countedQuantity': instance.countedQuantity,
};

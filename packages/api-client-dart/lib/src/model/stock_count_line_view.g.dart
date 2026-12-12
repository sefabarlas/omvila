// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_count_line_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StockCountLineViewCWProxy {
  StockCountLineView productId(String productId);

  StockCountLineView productName(String productName);

  StockCountLineView expectedQuantity(int expectedQuantity);

  StockCountLineView countedQuantity(int countedQuantity);

  StockCountLineView delta(int delta);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockCountLineView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockCountLineView(...).copyWith(id: 12, name: "My name")
  /// ```
  StockCountLineView call({
    String productId,
    String productName,
    int expectedQuantity,
    int countedQuantity,
    int delta,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStockCountLineView.copyWith(...)` or call `instanceOfStockCountLineView.copyWith.fieldName(value)` for a single field.
class _$StockCountLineViewCWProxyImpl implements _$StockCountLineViewCWProxy {
  const _$StockCountLineViewCWProxyImpl(this._value);

  final StockCountLineView _value;

  @override
  StockCountLineView productId(String productId) => call(productId: productId);

  @override
  StockCountLineView productName(String productName) =>
      call(productName: productName);

  @override
  StockCountLineView expectedQuantity(int expectedQuantity) =>
      call(expectedQuantity: expectedQuantity);

  @override
  StockCountLineView countedQuantity(int countedQuantity) =>
      call(countedQuantity: countedQuantity);

  @override
  StockCountLineView delta(int delta) => call(delta: delta);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockCountLineView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockCountLineView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StockCountLineView call({
    Object? productId = const $CopyWithPlaceholder(),
    Object? productName = const $CopyWithPlaceholder(),
    Object? expectedQuantity = const $CopyWithPlaceholder(),
    Object? countedQuantity = const $CopyWithPlaceholder(),
    Object? delta = const $CopyWithPlaceholder(),
  }) {
    return StockCountLineView(
      productId: productId == const $CopyWithPlaceholder() || productId == null
          ? _value.productId
          // ignore: cast_nullable_to_non_nullable
          : productId as String,
      productName:
          productName == const $CopyWithPlaceholder() || productName == null
          ? _value.productName
          // ignore: cast_nullable_to_non_nullable
          : productName as String,
      expectedQuantity:
          expectedQuantity == const $CopyWithPlaceholder() ||
              expectedQuantity == null
          ? _value.expectedQuantity
          // ignore: cast_nullable_to_non_nullable
          : expectedQuantity as int,
      countedQuantity:
          countedQuantity == const $CopyWithPlaceholder() ||
              countedQuantity == null
          ? _value.countedQuantity
          // ignore: cast_nullable_to_non_nullable
          : countedQuantity as int,
      delta: delta == const $CopyWithPlaceholder() || delta == null
          ? _value.delta
          // ignore: cast_nullable_to_non_nullable
          : delta as int,
    );
  }
}

extension $StockCountLineViewCopyWith on StockCountLineView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStockCountLineView.copyWith(...)` or `instanceOfStockCountLineView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StockCountLineViewCWProxy get copyWith =>
      _$StockCountLineViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockCountLineView _$StockCountLineViewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StockCountLineView', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'productId',
          'productName',
          'expectedQuantity',
          'countedQuantity',
          'delta',
        ],
      );
      final val = StockCountLineView(
        productId: $checkedConvert('productId', (v) => v as String),
        productName: $checkedConvert('productName', (v) => v as String),
        expectedQuantity: $checkedConvert(
          'expectedQuantity',
          (v) => (v as num).toInt(),
        ),
        countedQuantity: $checkedConvert(
          'countedQuantity',
          (v) => (v as num).toInt(),
        ),
        delta: $checkedConvert('delta', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$StockCountLineViewToJson(StockCountLineView instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'productName': instance.productName,
      'expectedQuantity': instance.expectedQuantity,
      'countedQuantity': instance.countedQuantity,
      'delta': instance.delta,
    };

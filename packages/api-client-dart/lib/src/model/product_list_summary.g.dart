// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_list_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductListSummaryCWProxy {
  ProductListSummary activeCount(int activeCount);

  ProductListSummary stockQuantity(int stockQuantity);

  ProductListSummary soldThisMonthQuantity(int soldThisMonthQuantity);

  ProductListSummary soldThisMonthAmount(Money soldThisMonthAmount);

  ProductListSummary lowStockCount(int lowStockCount);

  ProductListSummary outOfStockCount(int outOfStockCount);

  ProductListSummary lastCountedUtc(DateTime? lastCountedUtc);

  ProductListSummary lastCountedByName(String? lastCountedByName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductListSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductListSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductListSummary call({
    int activeCount,
    int stockQuantity,
    int soldThisMonthQuantity,
    Money soldThisMonthAmount,
    int lowStockCount,
    int outOfStockCount,
    DateTime? lastCountedUtc,
    String? lastCountedByName,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductListSummary.copyWith(...)` or call `instanceOfProductListSummary.copyWith.fieldName(value)` for a single field.
class _$ProductListSummaryCWProxyImpl implements _$ProductListSummaryCWProxy {
  const _$ProductListSummaryCWProxyImpl(this._value);

  final ProductListSummary _value;

  @override
  ProductListSummary activeCount(int activeCount) =>
      call(activeCount: activeCount);

  @override
  ProductListSummary stockQuantity(int stockQuantity) =>
      call(stockQuantity: stockQuantity);

  @override
  ProductListSummary soldThisMonthQuantity(int soldThisMonthQuantity) =>
      call(soldThisMonthQuantity: soldThisMonthQuantity);

  @override
  ProductListSummary soldThisMonthAmount(Money soldThisMonthAmount) =>
      call(soldThisMonthAmount: soldThisMonthAmount);

  @override
  ProductListSummary lowStockCount(int lowStockCount) =>
      call(lowStockCount: lowStockCount);

  @override
  ProductListSummary outOfStockCount(int outOfStockCount) =>
      call(outOfStockCount: outOfStockCount);

  @override
  ProductListSummary lastCountedUtc(DateTime? lastCountedUtc) =>
      call(lastCountedUtc: lastCountedUtc);

  @override
  ProductListSummary lastCountedByName(String? lastCountedByName) =>
      call(lastCountedByName: lastCountedByName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductListSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductListSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductListSummary call({
    Object? activeCount = const $CopyWithPlaceholder(),
    Object? stockQuantity = const $CopyWithPlaceholder(),
    Object? soldThisMonthQuantity = const $CopyWithPlaceholder(),
    Object? soldThisMonthAmount = const $CopyWithPlaceholder(),
    Object? lowStockCount = const $CopyWithPlaceholder(),
    Object? outOfStockCount = const $CopyWithPlaceholder(),
    Object? lastCountedUtc = const $CopyWithPlaceholder(),
    Object? lastCountedByName = const $CopyWithPlaceholder(),
  }) {
    return ProductListSummary(
      activeCount:
          activeCount == const $CopyWithPlaceholder() || activeCount == null
          ? _value.activeCount
          // ignore: cast_nullable_to_non_nullable
          : activeCount as int,
      stockQuantity:
          stockQuantity == const $CopyWithPlaceholder() || stockQuantity == null
          ? _value.stockQuantity
          // ignore: cast_nullable_to_non_nullable
          : stockQuantity as int,
      soldThisMonthQuantity:
          soldThisMonthQuantity == const $CopyWithPlaceholder() ||
              soldThisMonthQuantity == null
          ? _value.soldThisMonthQuantity
          // ignore: cast_nullable_to_non_nullable
          : soldThisMonthQuantity as int,
      soldThisMonthAmount:
          soldThisMonthAmount == const $CopyWithPlaceholder() ||
              soldThisMonthAmount == null
          ? _value.soldThisMonthAmount
          // ignore: cast_nullable_to_non_nullable
          : soldThisMonthAmount as Money,
      lowStockCount:
          lowStockCount == const $CopyWithPlaceholder() || lowStockCount == null
          ? _value.lowStockCount
          // ignore: cast_nullable_to_non_nullable
          : lowStockCount as int,
      outOfStockCount:
          outOfStockCount == const $CopyWithPlaceholder() ||
              outOfStockCount == null
          ? _value.outOfStockCount
          // ignore: cast_nullable_to_non_nullable
          : outOfStockCount as int,
      lastCountedUtc: lastCountedUtc == const $CopyWithPlaceholder()
          ? _value.lastCountedUtc
          // ignore: cast_nullable_to_non_nullable
          : lastCountedUtc as DateTime?,
      lastCountedByName: lastCountedByName == const $CopyWithPlaceholder()
          ? _value.lastCountedByName
          // ignore: cast_nullable_to_non_nullable
          : lastCountedByName as String?,
    );
  }
}

extension $ProductListSummaryCopyWith on ProductListSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductListSummary.copyWith(...)` or `instanceOfProductListSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductListSummaryCWProxy get copyWith =>
      _$ProductListSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductListSummary _$ProductListSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProductListSummary', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'activeCount',
      'stockQuantity',
      'soldThisMonthQuantity',
      'soldThisMonthAmount',
      'lowStockCount',
      'outOfStockCount',
      'lastCountedUtc',
    ],
  );
  final val = ProductListSummary(
    activeCount: $checkedConvert('activeCount', (v) => (v as num).toInt()),
    stockQuantity: $checkedConvert('stockQuantity', (v) => (v as num).toInt()),
    soldThisMonthQuantity: $checkedConvert(
      'soldThisMonthQuantity',
      (v) => (v as num).toInt(),
    ),
    soldThisMonthAmount: $checkedConvert(
      'soldThisMonthAmount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    lowStockCount: $checkedConvert('lowStockCount', (v) => (v as num).toInt()),
    outOfStockCount: $checkedConvert(
      'outOfStockCount',
      (v) => (v as num).toInt(),
    ),
    lastCountedUtc: $checkedConvert(
      'lastCountedUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    lastCountedByName: $checkedConvert(
      'lastCountedByName',
      (v) => v as String?,
    ),
  );
  return val;
});

Map<String, dynamic> _$ProductListSummaryToJson(ProductListSummary instance) =>
    <String, dynamic>{
      'activeCount': instance.activeCount,
      'stockQuantity': instance.stockQuantity,
      'soldThisMonthQuantity': instance.soldThisMonthQuantity,
      'soldThisMonthAmount': instance.soldThisMonthAmount.toJson(),
      'lowStockCount': instance.lowStockCount,
      'outOfStockCount': instance.outOfStockCount,
      'lastCountedUtc': instance.lastCountedUtc?.toIso8601String(),
      'lastCountedByName': ?instance.lastCountedByName,
    };

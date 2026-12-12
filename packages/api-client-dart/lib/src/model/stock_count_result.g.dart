// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_count_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StockCountResultCWProxy {
  StockCountResult id(String id);

  StockCountResult branchId(String branchId);

  StockCountResult countedUtc(DateTime countedUtc);

  StockCountResult countedByName(String? countedByName);

  StockCountResult lines(List<StockCountLineView> lines);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockCountResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockCountResult(...).copyWith(id: 12, name: "My name")
  /// ```
  StockCountResult call({
    String id,
    String branchId,
    DateTime countedUtc,
    String? countedByName,
    List<StockCountLineView> lines,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStockCountResult.copyWith(...)` or call `instanceOfStockCountResult.copyWith.fieldName(value)` for a single field.
class _$StockCountResultCWProxyImpl implements _$StockCountResultCWProxy {
  const _$StockCountResultCWProxyImpl(this._value);

  final StockCountResult _value;

  @override
  StockCountResult id(String id) => call(id: id);

  @override
  StockCountResult branchId(String branchId) => call(branchId: branchId);

  @override
  StockCountResult countedUtc(DateTime countedUtc) =>
      call(countedUtc: countedUtc);

  @override
  StockCountResult countedByName(String? countedByName) =>
      call(countedByName: countedByName);

  @override
  StockCountResult lines(List<StockCountLineView> lines) => call(lines: lines);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockCountResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockCountResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StockCountResult call({
    Object? id = const $CopyWithPlaceholder(),
    Object? branchId = const $CopyWithPlaceholder(),
    Object? countedUtc = const $CopyWithPlaceholder(),
    Object? countedByName = const $CopyWithPlaceholder(),
    Object? lines = const $CopyWithPlaceholder(),
  }) {
    return StockCountResult(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      countedUtc:
          countedUtc == const $CopyWithPlaceholder() || countedUtc == null
          ? _value.countedUtc
          // ignore: cast_nullable_to_non_nullable
          : countedUtc as DateTime,
      countedByName: countedByName == const $CopyWithPlaceholder()
          ? _value.countedByName
          // ignore: cast_nullable_to_non_nullable
          : countedByName as String?,
      lines: lines == const $CopyWithPlaceholder() || lines == null
          ? _value.lines
          // ignore: cast_nullable_to_non_nullable
          : lines as List<StockCountLineView>,
    );
  }
}

extension $StockCountResultCopyWith on StockCountResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStockCountResult.copyWith(...)` or `instanceOfStockCountResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StockCountResultCWProxy get copyWith => _$StockCountResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockCountResult _$StockCountResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StockCountResult', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['id', 'branchId', 'countedUtc', 'lines'],
      );
      final val = StockCountResult(
        id: $checkedConvert('id', (v) => v as String),
        branchId: $checkedConvert('branchId', (v) => v as String),
        countedUtc: $checkedConvert(
          'countedUtc',
          (v) => DateTime.parse(v as String),
        ),
        countedByName: $checkedConvert('countedByName', (v) => v as String?),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map(
                (e) => StockCountLineView.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StockCountResultToJson(StockCountResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'branchId': instance.branchId,
      'countedUtc': instance.countedUtc.toIso8601String(),
      'countedByName': ?instance.countedByName,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_count_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StockCountRequestCWProxy {
  StockCountRequest branchId(String branchId);

  StockCountRequest note(String? note);

  StockCountRequest lines(List<StockCountLineRequest> lines);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockCountRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockCountRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  StockCountRequest call({
    String branchId,
    String? note,
    List<StockCountLineRequest> lines,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStockCountRequest.copyWith(...)` or call `instanceOfStockCountRequest.copyWith.fieldName(value)` for a single field.
class _$StockCountRequestCWProxyImpl implements _$StockCountRequestCWProxy {
  const _$StockCountRequestCWProxyImpl(this._value);

  final StockCountRequest _value;

  @override
  StockCountRequest branchId(String branchId) => call(branchId: branchId);

  @override
  StockCountRequest note(String? note) => call(note: note);

  @override
  StockCountRequest lines(List<StockCountLineRequest> lines) =>
      call(lines: lines);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockCountRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockCountRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StockCountRequest call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? lines = const $CopyWithPlaceholder(),
  }) {
    return StockCountRequest(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      lines: lines == const $CopyWithPlaceholder() || lines == null
          ? _value.lines
          // ignore: cast_nullable_to_non_nullable
          : lines as List<StockCountLineRequest>,
    );
  }
}

extension $StockCountRequestCopyWith on StockCountRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStockCountRequest.copyWith(...)` or `instanceOfStockCountRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StockCountRequestCWProxy get copyWith =>
      _$StockCountRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockCountRequest _$StockCountRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('StockCountRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['branchId', 'lines']);
      final val = StockCountRequest(
        branchId: $checkedConvert('branchId', (v) => v as String),
        note: $checkedConvert('note', (v) => v as String?),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    StockCountLineRequest.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$StockCountRequestToJson(StockCountRequest instance) =>
    <String, dynamic>{
      'branchId': instance.branchId,
      'note': instance.note,
      'lines': instance.lines.map((e) => e.toJson()).toList(),
    };

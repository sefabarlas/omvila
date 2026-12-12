// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_movement_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StockMovementRequestCWProxy {
  StockMovementRequest branchId(String branchId);

  StockMovementRequest kind(StockMovementRequestKindEnum kind);

  StockMovementRequest quantity(int quantity);

  StockMovementRequest note(String? note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockMovementRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockMovementRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  StockMovementRequest call({
    String branchId,
    StockMovementRequestKindEnum kind,
    int quantity,
    String? note,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStockMovementRequest.copyWith(...)` or call `instanceOfStockMovementRequest.copyWith.fieldName(value)` for a single field.
class _$StockMovementRequestCWProxyImpl
    implements _$StockMovementRequestCWProxy {
  const _$StockMovementRequestCWProxyImpl(this._value);

  final StockMovementRequest _value;

  @override
  StockMovementRequest branchId(String branchId) => call(branchId: branchId);

  @override
  StockMovementRequest kind(StockMovementRequestKindEnum kind) =>
      call(kind: kind);

  @override
  StockMovementRequest quantity(int quantity) => call(quantity: quantity);

  @override
  StockMovementRequest note(String? note) => call(note: note);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StockMovementRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StockMovementRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StockMovementRequest call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
  }) {
    return StockMovementRequest(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as StockMovementRequestKindEnum,
      quantity: quantity == const $CopyWithPlaceholder() || quantity == null
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
    );
  }
}

extension $StockMovementRequestCopyWith on StockMovementRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStockMovementRequest.copyWith(...)` or `instanceOfStockMovementRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StockMovementRequestCWProxy get copyWith =>
      _$StockMovementRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockMovementRequest _$StockMovementRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StockMovementRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['branchId', 'kind', 'quantity']);
  final val = StockMovementRequest(
    branchId: $checkedConvert('branchId', (v) => v as String),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(
        _$StockMovementRequestKindEnumEnumMap,
        v,
        unknownValue: StockMovementRequestKindEnum.unknownDefaultOpenApi,
      ),
    ),
    quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
    note: $checkedConvert('note', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$StockMovementRequestToJson(
  StockMovementRequest instance,
) => <String, dynamic>{
  'branchId': instance.branchId,
  'kind': _$StockMovementRequestKindEnumEnumMap[instance.kind]!,
  'quantity': instance.quantity,
  'note': instance.note,
};

const _$StockMovementRequestKindEnumEnumMap = {
  StockMovementRequestKindEnum.received: 'Received',
  StockMovementRequestKindEnum.consumed: 'Consumed',
  StockMovementRequestKindEnum.damaged: 'Damaged',
  StockMovementRequestKindEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

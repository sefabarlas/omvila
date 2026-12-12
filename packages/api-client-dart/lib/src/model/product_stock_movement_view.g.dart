// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_stock_movement_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductStockMovementViewCWProxy {
  ProductStockMovementView id(String id);

  ProductStockMovementView kind(ProductStockMovementKind kind);

  ProductStockMovementView delta(int delta);

  ProductStockMovementView occurredUtc(DateTime occurredUtc);

  ProductStockMovementView byName(String? byName);

  ProductStockMovementView note(String? note);

  ProductStockMovementView productSaleId(String? productSaleId);

  ProductStockMovementView isWalkInSale(bool? isWalkInSale);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductStockMovementView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductStockMovementView(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductStockMovementView call({
    String id,
    ProductStockMovementKind kind,
    int delta,
    DateTime occurredUtc,
    String? byName,
    String? note,
    String? productSaleId,
    bool? isWalkInSale,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductStockMovementView.copyWith(...)` or call `instanceOfProductStockMovementView.copyWith.fieldName(value)` for a single field.
class _$ProductStockMovementViewCWProxyImpl
    implements _$ProductStockMovementViewCWProxy {
  const _$ProductStockMovementViewCWProxyImpl(this._value);

  final ProductStockMovementView _value;

  @override
  ProductStockMovementView id(String id) => call(id: id);

  @override
  ProductStockMovementView kind(ProductStockMovementKind kind) =>
      call(kind: kind);

  @override
  ProductStockMovementView delta(int delta) => call(delta: delta);

  @override
  ProductStockMovementView occurredUtc(DateTime occurredUtc) =>
      call(occurredUtc: occurredUtc);

  @override
  ProductStockMovementView byName(String? byName) => call(byName: byName);

  @override
  ProductStockMovementView note(String? note) => call(note: note);

  @override
  ProductStockMovementView productSaleId(String? productSaleId) =>
      call(productSaleId: productSaleId);

  @override
  ProductStockMovementView isWalkInSale(bool? isWalkInSale) =>
      call(isWalkInSale: isWalkInSale);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductStockMovementView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductStockMovementView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductStockMovementView call({
    Object? id = const $CopyWithPlaceholder(),
    Object? kind = const $CopyWithPlaceholder(),
    Object? delta = const $CopyWithPlaceholder(),
    Object? occurredUtc = const $CopyWithPlaceholder(),
    Object? byName = const $CopyWithPlaceholder(),
    Object? note = const $CopyWithPlaceholder(),
    Object? productSaleId = const $CopyWithPlaceholder(),
    Object? isWalkInSale = const $CopyWithPlaceholder(),
  }) {
    return ProductStockMovementView(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      kind: kind == const $CopyWithPlaceholder() || kind == null
          ? _value.kind
          // ignore: cast_nullable_to_non_nullable
          : kind as ProductStockMovementKind,
      delta: delta == const $CopyWithPlaceholder() || delta == null
          ? _value.delta
          // ignore: cast_nullable_to_non_nullable
          : delta as int,
      occurredUtc:
          occurredUtc == const $CopyWithPlaceholder() || occurredUtc == null
          ? _value.occurredUtc
          // ignore: cast_nullable_to_non_nullable
          : occurredUtc as DateTime,
      byName: byName == const $CopyWithPlaceholder()
          ? _value.byName
          // ignore: cast_nullable_to_non_nullable
          : byName as String?,
      note: note == const $CopyWithPlaceholder()
          ? _value.note
          // ignore: cast_nullable_to_non_nullable
          : note as String?,
      productSaleId: productSaleId == const $CopyWithPlaceholder()
          ? _value.productSaleId
          // ignore: cast_nullable_to_non_nullable
          : productSaleId as String?,
      isWalkInSale: isWalkInSale == const $CopyWithPlaceholder()
          ? _value.isWalkInSale
          // ignore: cast_nullable_to_non_nullable
          : isWalkInSale as bool?,
    );
  }
}

extension $ProductStockMovementViewCopyWith on ProductStockMovementView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductStockMovementView.copyWith(...)` or `instanceOfProductStockMovementView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductStockMovementViewCWProxy get copyWith =>
      _$ProductStockMovementViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductStockMovementView _$ProductStockMovementViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ProductStockMovementView', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'kind', 'delta', 'occurredUtc']);
  final val = ProductStockMovementView(
    id: $checkedConvert('id', (v) => v as String),
    kind: $checkedConvert(
      'kind',
      (v) => $enumDecode(
        _$ProductStockMovementKindEnumMap,
        v,
        unknownValue: ProductStockMovementKind.unknownDefaultOpenApi,
      ),
    ),
    delta: $checkedConvert('delta', (v) => (v as num).toInt()),
    occurredUtc: $checkedConvert(
      'occurredUtc',
      (v) => DateTime.parse(v as String),
    ),
    byName: $checkedConvert('byName', (v) => v as String?),
    note: $checkedConvert('note', (v) => v as String?),
    productSaleId: $checkedConvert('productSaleId', (v) => v as String?),
    isWalkInSale: $checkedConvert('isWalkInSale', (v) => v as bool?),
  );
  return val;
});

Map<String, dynamic> _$ProductStockMovementViewToJson(
  ProductStockMovementView instance,
) => <String, dynamic>{
  'id': instance.id,
  'kind': _$ProductStockMovementKindEnumMap[instance.kind]!,
  'delta': instance.delta,
  'occurredUtc': instance.occurredUtc.toIso8601String(),
  'byName': ?instance.byName,
  'note': ?instance.note,
  'productSaleId': ?instance.productSaleId,
  'isWalkInSale': ?instance.isWalkInSale,
};

const _$ProductStockMovementKindEnumMap = {
  ProductStockMovementKind.received: 'Received',
  ProductStockMovementKind.sold: 'Sold',
  ProductStockMovementKind.returned: 'Returned',
  ProductStockMovementKind.consumed: 'Consumed',
  ProductStockMovementKind.damaged: 'Damaged',
  ProductStockMovementKind.counted: 'Counted',
  ProductStockMovementKind.unknownDefaultOpenApi: 'unknown_default_open_api',
};

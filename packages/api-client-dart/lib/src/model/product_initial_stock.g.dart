// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_initial_stock.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductInitialStockCWProxy {
  ProductInitialStock branchId(String branchId);

  ProductInitialStock quantity(int quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductInitialStock(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductInitialStock(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductInitialStock call({String branchId, int quantity});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductInitialStock.copyWith(...)` or call `instanceOfProductInitialStock.copyWith.fieldName(value)` for a single field.
class _$ProductInitialStockCWProxyImpl implements _$ProductInitialStockCWProxy {
  const _$ProductInitialStockCWProxyImpl(this._value);

  final ProductInitialStock _value;

  @override
  ProductInitialStock branchId(String branchId) => call(branchId: branchId);

  @override
  ProductInitialStock quantity(int quantity) => call(quantity: quantity);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductInitialStock(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductInitialStock(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductInitialStock call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
  }) {
    return ProductInitialStock(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      quantity: quantity == const $CopyWithPlaceholder() || quantity == null
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int,
    );
  }
}

extension $ProductInitialStockCopyWith on ProductInitialStock {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductInitialStock.copyWith(...)` or `instanceOfProductInitialStock.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductInitialStockCWProxy get copyWith =>
      _$ProductInitialStockCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductInitialStock _$ProductInitialStockFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProductInitialStock', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['branchId', 'quantity']);
      final val = ProductInitialStock(
        branchId: $checkedConvert('branchId', (v) => v as String),
        quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ProductInitialStockToJson(
  ProductInitialStock instance,
) => <String, dynamic>{
  'branchId': instance.branchId,
  'quantity': instance.quantity,
};

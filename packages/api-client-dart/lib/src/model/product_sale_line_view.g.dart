// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_sale_line_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductSaleLineViewCWProxy {
  ProductSaleLineView id(String id);

  ProductSaleLineView productId(String productId);

  ProductSaleLineView name(String name);

  ProductSaleLineView unitPrice(Money unitPrice);

  ProductSaleLineView quantity(int quantity);

  ProductSaleLineView returnedQuantity(int returnedQuantity);

  ProductSaleLineView lineTotal(Money lineTotal);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductSaleLineView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductSaleLineView(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductSaleLineView call({
    String id,
    String productId,
    String name,
    Money unitPrice,
    int quantity,
    int returnedQuantity,
    Money lineTotal,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductSaleLineView.copyWith(...)` or call `instanceOfProductSaleLineView.copyWith.fieldName(value)` for a single field.
class _$ProductSaleLineViewCWProxyImpl implements _$ProductSaleLineViewCWProxy {
  const _$ProductSaleLineViewCWProxyImpl(this._value);

  final ProductSaleLineView _value;

  @override
  ProductSaleLineView id(String id) => call(id: id);

  @override
  ProductSaleLineView productId(String productId) => call(productId: productId);

  @override
  ProductSaleLineView name(String name) => call(name: name);

  @override
  ProductSaleLineView unitPrice(Money unitPrice) => call(unitPrice: unitPrice);

  @override
  ProductSaleLineView quantity(int quantity) => call(quantity: quantity);

  @override
  ProductSaleLineView returnedQuantity(int returnedQuantity) =>
      call(returnedQuantity: returnedQuantity);

  @override
  ProductSaleLineView lineTotal(Money lineTotal) => call(lineTotal: lineTotal);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductSaleLineView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductSaleLineView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductSaleLineView call({
    Object? id = const $CopyWithPlaceholder(),
    Object? productId = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? unitPrice = const $CopyWithPlaceholder(),
    Object? quantity = const $CopyWithPlaceholder(),
    Object? returnedQuantity = const $CopyWithPlaceholder(),
    Object? lineTotal = const $CopyWithPlaceholder(),
  }) {
    return ProductSaleLineView(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      productId: productId == const $CopyWithPlaceholder() || productId == null
          ? _value.productId
          // ignore: cast_nullable_to_non_nullable
          : productId as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      unitPrice: unitPrice == const $CopyWithPlaceholder() || unitPrice == null
          ? _value.unitPrice
          // ignore: cast_nullable_to_non_nullable
          : unitPrice as Money,
      quantity: quantity == const $CopyWithPlaceholder() || quantity == null
          ? _value.quantity
          // ignore: cast_nullable_to_non_nullable
          : quantity as int,
      returnedQuantity:
          returnedQuantity == const $CopyWithPlaceholder() ||
              returnedQuantity == null
          ? _value.returnedQuantity
          // ignore: cast_nullable_to_non_nullable
          : returnedQuantity as int,
      lineTotal: lineTotal == const $CopyWithPlaceholder() || lineTotal == null
          ? _value.lineTotal
          // ignore: cast_nullable_to_non_nullable
          : lineTotal as Money,
    );
  }
}

extension $ProductSaleLineViewCopyWith on ProductSaleLineView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductSaleLineView.copyWith(...)` or `instanceOfProductSaleLineView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductSaleLineViewCWProxy get copyWith =>
      _$ProductSaleLineViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductSaleLineView _$ProductSaleLineViewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProductSaleLineView', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'productId',
          'name',
          'unitPrice',
          'quantity',
          'returnedQuantity',
          'lineTotal',
        ],
      );
      final val = ProductSaleLineView(
        id: $checkedConvert('id', (v) => v as String),
        productId: $checkedConvert('productId', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        unitPrice: $checkedConvert(
          'unitPrice',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        quantity: $checkedConvert('quantity', (v) => (v as num).toInt()),
        returnedQuantity: $checkedConvert(
          'returnedQuantity',
          (v) => (v as num).toInt(),
        ),
        lineTotal: $checkedConvert(
          'lineTotal',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ProductSaleLineViewToJson(
  ProductSaleLineView instance,
) => <String, dynamic>{
  'id': instance.id,
  'productId': instance.productId,
  'name': instance.name,
  'unitPrice': instance.unitPrice.toJson(),
  'quantity': instance.quantity,
  'returnedQuantity': instance.returnedQuantity,
  'lineTotal': instance.lineTotal.toJson(),
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_return_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ProductReturnViewCWProxy {
  ProductReturnView id(String id);

  ProductReturnView amount(Money amount);

  ProductReturnView restock(bool restock);

  ProductReturnView reason(String reason);

  ProductReturnView byName(String? byName);

  ProductReturnView returnedUtc(DateTime returnedUtc);

  ProductReturnView lines(List<ProductReturnLineView> lines);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductReturnView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductReturnView(...).copyWith(id: 12, name: "My name")
  /// ```
  ProductReturnView call({
    String id,
    Money amount,
    bool restock,
    String reason,
    String? byName,
    DateTime returnedUtc,
    List<ProductReturnLineView> lines,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfProductReturnView.copyWith(...)` or call `instanceOfProductReturnView.copyWith.fieldName(value)` for a single field.
class _$ProductReturnViewCWProxyImpl implements _$ProductReturnViewCWProxy {
  const _$ProductReturnViewCWProxyImpl(this._value);

  final ProductReturnView _value;

  @override
  ProductReturnView id(String id) => call(id: id);

  @override
  ProductReturnView amount(Money amount) => call(amount: amount);

  @override
  ProductReturnView restock(bool restock) => call(restock: restock);

  @override
  ProductReturnView reason(String reason) => call(reason: reason);

  @override
  ProductReturnView byName(String? byName) => call(byName: byName);

  @override
  ProductReturnView returnedUtc(DateTime returnedUtc) =>
      call(returnedUtc: returnedUtc);

  @override
  ProductReturnView lines(List<ProductReturnLineView> lines) =>
      call(lines: lines);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ProductReturnView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ProductReturnView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ProductReturnView call({
    Object? id = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? restock = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? byName = const $CopyWithPlaceholder(),
    Object? returnedUtc = const $CopyWithPlaceholder(),
    Object? lines = const $CopyWithPlaceholder(),
  }) {
    return ProductReturnView(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      restock: restock == const $CopyWithPlaceholder() || restock == null
          ? _value.restock
          // ignore: cast_nullable_to_non_nullable
          : restock as bool,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
      byName: byName == const $CopyWithPlaceholder()
          ? _value.byName
          // ignore: cast_nullable_to_non_nullable
          : byName as String?,
      returnedUtc:
          returnedUtc == const $CopyWithPlaceholder() || returnedUtc == null
          ? _value.returnedUtc
          // ignore: cast_nullable_to_non_nullable
          : returnedUtc as DateTime,
      lines: lines == const $CopyWithPlaceholder() || lines == null
          ? _value.lines
          // ignore: cast_nullable_to_non_nullable
          : lines as List<ProductReturnLineView>,
    );
  }
}

extension $ProductReturnViewCopyWith on ProductReturnView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfProductReturnView.copyWith(...)` or `instanceOfProductReturnView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ProductReturnViewCWProxy get copyWith =>
      _$ProductReturnViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductReturnView _$ProductReturnViewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ProductReturnView', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'amount',
          'restock',
          'reason',
          'returnedUtc',
          'lines',
        ],
      );
      final val = ProductReturnView(
        id: $checkedConvert('id', (v) => v as String),
        amount: $checkedConvert(
          'amount',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        restock: $checkedConvert('restock', (v) => v as bool),
        reason: $checkedConvert('reason', (v) => v as String),
        byName: $checkedConvert('byName', (v) => v as String?),
        returnedUtc: $checkedConvert(
          'returnedUtc',
          (v) => DateTime.parse(v as String),
        ),
        lines: $checkedConvert(
          'lines',
          (v) => (v as List<dynamic>)
              .map(
                (e) =>
                    ProductReturnLineView.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ProductReturnViewToJson(ProductReturnView instance) =>
    <String, dynamic>{
      'id': instance.id,
      'amount': instance.amount.toJson(),
      'restock': instance.restock,
      'reason': instance.reason,
      'byName': ?instance.byName,
      'returnedUtc': instance.returnedUtc.toIso8601String(),
      'lines': instance.lines.map((e) => e.toJson()).toList(),
    };

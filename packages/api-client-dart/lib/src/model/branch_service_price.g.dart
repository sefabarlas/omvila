// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_service_price.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BranchServicePriceCWProxy {
  BranchServicePrice price(Money price);

  BranchServicePrice durationOverrideMinutes(int? durationOverrideMinutes);

  BranchServicePrice isAvailable(bool isAvailable);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BranchServicePrice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BranchServicePrice(...).copyWith(id: 12, name: "My name")
  /// ```
  BranchServicePrice call({
    Money price,
    int? durationOverrideMinutes,
    bool isAvailable,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBranchServicePrice.copyWith(...)` or call `instanceOfBranchServicePrice.copyWith.fieldName(value)` for a single field.
class _$BranchServicePriceCWProxyImpl implements _$BranchServicePriceCWProxy {
  const _$BranchServicePriceCWProxyImpl(this._value);

  final BranchServicePrice _value;

  @override
  BranchServicePrice price(Money price) => call(price: price);

  @override
  BranchServicePrice durationOverrideMinutes(int? durationOverrideMinutes) =>
      call(durationOverrideMinutes: durationOverrideMinutes);

  @override
  BranchServicePrice isAvailable(bool isAvailable) =>
      call(isAvailable: isAvailable);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BranchServicePrice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BranchServicePrice(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BranchServicePrice call({
    Object? price = const $CopyWithPlaceholder(),
    Object? durationOverrideMinutes = const $CopyWithPlaceholder(),
    Object? isAvailable = const $CopyWithPlaceholder(),
  }) {
    return BranchServicePrice(
      price: price == const $CopyWithPlaceholder() || price == null
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money,
      durationOverrideMinutes:
          durationOverrideMinutes == const $CopyWithPlaceholder()
          ? _value.durationOverrideMinutes
          // ignore: cast_nullable_to_non_nullable
          : durationOverrideMinutes as int?,
      isAvailable:
          isAvailable == const $CopyWithPlaceholder() || isAvailable == null
          ? _value.isAvailable
          // ignore: cast_nullable_to_non_nullable
          : isAvailable as bool,
    );
  }
}

extension $BranchServicePriceCopyWith on BranchServicePrice {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBranchServicePrice.copyWith(...)` or `instanceOfBranchServicePrice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BranchServicePriceCWProxy get copyWith =>
      _$BranchServicePriceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchServicePrice _$BranchServicePriceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BranchServicePrice', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['price', 'isAvailable']);
      final val = BranchServicePrice(
        price: $checkedConvert(
          'price',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        durationOverrideMinutes: $checkedConvert(
          'durationOverrideMinutes',
          (v) => (v as num?)?.toInt(),
        ),
        isAvailable: $checkedConvert('isAvailable', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$BranchServicePriceToJson(BranchServicePrice instance) =>
    <String, dynamic>{
      'price': instance.price.toJson(),
      'durationOverrideMinutes': instance.durationOverrideMinutes,
      'isAvailable': instance.isAvailable,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_detail_credits.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandDetailCreditsCWProxy {
  AdminBrandDetailCredits balance(int balance);

  AdminBrandDetailCredits estimatedDaysLeft(int? estimatedDaysLeft);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandDetailCredits(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandDetailCredits(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandDetailCredits call({int balance, int? estimatedDaysLeft});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandDetailCredits.copyWith(...)` or call `instanceOfAdminBrandDetailCredits.copyWith.fieldName(value)` for a single field.
class _$AdminBrandDetailCreditsCWProxyImpl
    implements _$AdminBrandDetailCreditsCWProxy {
  const _$AdminBrandDetailCreditsCWProxyImpl(this._value);

  final AdminBrandDetailCredits _value;

  @override
  AdminBrandDetailCredits balance(int balance) => call(balance: balance);

  @override
  AdminBrandDetailCredits estimatedDaysLeft(int? estimatedDaysLeft) =>
      call(estimatedDaysLeft: estimatedDaysLeft);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandDetailCredits(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandDetailCredits(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandDetailCredits call({
    Object? balance = const $CopyWithPlaceholder(),
    Object? estimatedDaysLeft = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandDetailCredits(
      balance: balance == const $CopyWithPlaceholder() || balance == null
          ? _value.balance
          // ignore: cast_nullable_to_non_nullable
          : balance as int,
      estimatedDaysLeft: estimatedDaysLeft == const $CopyWithPlaceholder()
          ? _value.estimatedDaysLeft
          // ignore: cast_nullable_to_non_nullable
          : estimatedDaysLeft as int?,
    );
  }
}

extension $AdminBrandDetailCreditsCopyWith on AdminBrandDetailCredits {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandDetailCredits.copyWith(...)` or `instanceOfAdminBrandDetailCredits.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandDetailCreditsCWProxy get copyWith =>
      _$AdminBrandDetailCreditsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandDetailCredits _$AdminBrandDetailCreditsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandDetailCredits', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['balance', 'estimatedDaysLeft']);
  final val = AdminBrandDetailCredits(
    balance: $checkedConvert('balance', (v) => (v as num).toInt()),
    estimatedDaysLeft: $checkedConvert(
      'estimatedDaysLeft',
      (v) => (v as num?)?.toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandDetailCreditsToJson(
  AdminBrandDetailCredits instance,
) => <String, dynamic>{
  'balance': instance.balance,
  'estimatedDaysLeft': instance.estimatedDaysLeft,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_session_sms_credits.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageSessionSmsCreditsCWProxy {
  ManageSessionSmsCredits balance(int balance);

  ManageSessionSmsCredits isLow(bool isLow);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSessionSmsCredits(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSessionSmsCredits(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageSessionSmsCredits call({int balance, bool isLow});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageSessionSmsCredits.copyWith(...)` or call `instanceOfManageSessionSmsCredits.copyWith.fieldName(value)` for a single field.
class _$ManageSessionSmsCreditsCWProxyImpl
    implements _$ManageSessionSmsCreditsCWProxy {
  const _$ManageSessionSmsCreditsCWProxyImpl(this._value);

  final ManageSessionSmsCredits _value;

  @override
  ManageSessionSmsCredits balance(int balance) => call(balance: balance);

  @override
  ManageSessionSmsCredits isLow(bool isLow) => call(isLow: isLow);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSessionSmsCredits(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSessionSmsCredits(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageSessionSmsCredits call({
    Object? balance = const $CopyWithPlaceholder(),
    Object? isLow = const $CopyWithPlaceholder(),
  }) {
    return ManageSessionSmsCredits(
      balance: balance == const $CopyWithPlaceholder() || balance == null
          ? _value.balance
          // ignore: cast_nullable_to_non_nullable
          : balance as int,
      isLow: isLow == const $CopyWithPlaceholder() || isLow == null
          ? _value.isLow
          // ignore: cast_nullable_to_non_nullable
          : isLow as bool,
    );
  }
}

extension $ManageSessionSmsCreditsCopyWith on ManageSessionSmsCredits {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageSessionSmsCredits.copyWith(...)` or `instanceOfManageSessionSmsCredits.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageSessionSmsCreditsCWProxy get copyWith =>
      _$ManageSessionSmsCreditsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageSessionSmsCredits _$ManageSessionSmsCreditsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageSessionSmsCredits', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['balance', 'isLow']);
  final val = ManageSessionSmsCredits(
    balance: $checkedConvert('balance', (v) => (v as num).toInt()),
    isLow: $checkedConvert('isLow', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$ManageSessionSmsCreditsToJson(
  ManageSessionSmsCredits instance,
) => <String, dynamic>{'balance': instance.balance, 'isLow': instance.isLow};

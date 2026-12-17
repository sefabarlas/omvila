// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_deletion_confirm.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AccountDeletionConfirmCWProxy {
  AccountDeletionConfirm otpId(String otpId);

  AccountDeletionConfirm code(String code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AccountDeletionConfirm(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AccountDeletionConfirm(...).copyWith(id: 12, name: "My name")
  /// ```
  AccountDeletionConfirm call({String otpId, String code});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAccountDeletionConfirm.copyWith(...)` or call `instanceOfAccountDeletionConfirm.copyWith.fieldName(value)` for a single field.
class _$AccountDeletionConfirmCWProxyImpl
    implements _$AccountDeletionConfirmCWProxy {
  const _$AccountDeletionConfirmCWProxyImpl(this._value);

  final AccountDeletionConfirm _value;

  @override
  AccountDeletionConfirm otpId(String otpId) => call(otpId: otpId);

  @override
  AccountDeletionConfirm code(String code) => call(code: code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AccountDeletionConfirm(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AccountDeletionConfirm(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AccountDeletionConfirm call({
    Object? otpId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
  }) {
    return AccountDeletionConfirm(
      otpId: otpId == const $CopyWithPlaceholder() || otpId == null
          ? _value.otpId
          // ignore: cast_nullable_to_non_nullable
          : otpId as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
    );
  }
}

extension $AccountDeletionConfirmCopyWith on AccountDeletionConfirm {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAccountDeletionConfirm.copyWith(...)` or `instanceOfAccountDeletionConfirm.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AccountDeletionConfirmCWProxy get copyWith =>
      _$AccountDeletionConfirmCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AccountDeletionConfirm _$AccountDeletionConfirmFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AccountDeletionConfirm', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['otpId', 'code']);
  final val = AccountDeletionConfirm(
    otpId: $checkedConvert('otpId', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AccountDeletionConfirmToJson(
  AccountDeletionConfirm instance,
) => <String, dynamic>{'otpId': instance.otpId, 'code': instance.code};

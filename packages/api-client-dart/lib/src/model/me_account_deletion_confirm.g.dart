// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_account_deletion_confirm.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeAccountDeletionConfirmCWProxy {
  MeAccountDeletionConfirm otpId(String otpId);

  MeAccountDeletionConfirm code(String code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAccountDeletionConfirm(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAccountDeletionConfirm(...).copyWith(id: 12, name: "My name")
  /// ```
  MeAccountDeletionConfirm call({String otpId, String code});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeAccountDeletionConfirm.copyWith(...)` or call `instanceOfMeAccountDeletionConfirm.copyWith.fieldName(value)` for a single field.
class _$MeAccountDeletionConfirmCWProxyImpl
    implements _$MeAccountDeletionConfirmCWProxy {
  const _$MeAccountDeletionConfirmCWProxyImpl(this._value);

  final MeAccountDeletionConfirm _value;

  @override
  MeAccountDeletionConfirm otpId(String otpId) => call(otpId: otpId);

  @override
  MeAccountDeletionConfirm code(String code) => call(code: code);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeAccountDeletionConfirm(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeAccountDeletionConfirm(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeAccountDeletionConfirm call({
    Object? otpId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
  }) {
    return MeAccountDeletionConfirm(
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

extension $MeAccountDeletionConfirmCopyWith on MeAccountDeletionConfirm {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeAccountDeletionConfirm.copyWith(...)` or `instanceOfMeAccountDeletionConfirm.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeAccountDeletionConfirmCWProxy get copyWith =>
      _$MeAccountDeletionConfirmCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeAccountDeletionConfirm _$MeAccountDeletionConfirmFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MeAccountDeletionConfirm', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['otpId', 'code']);
  final val = MeAccountDeletionConfirm(
    otpId: $checkedConvert('otpId', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$MeAccountDeletionConfirmToJson(
  MeAccountDeletionConfirm instance,
) => <String, dynamic>{'otpId': instance.otpId, 'code': instance.code};

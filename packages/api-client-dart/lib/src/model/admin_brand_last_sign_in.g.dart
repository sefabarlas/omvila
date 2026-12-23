// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_last_sign_in.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandLastSignInCWProxy {
  AdminBrandLastSignIn signedInUtc(DateTime signedInUtc);

  AdminBrandLastSignIn fullName(String fullName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandLastSignIn(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandLastSignIn(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandLastSignIn call({DateTime signedInUtc, String fullName});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandLastSignIn.copyWith(...)` or call `instanceOfAdminBrandLastSignIn.copyWith.fieldName(value)` for a single field.
class _$AdminBrandLastSignInCWProxyImpl
    implements _$AdminBrandLastSignInCWProxy {
  const _$AdminBrandLastSignInCWProxyImpl(this._value);

  final AdminBrandLastSignIn _value;

  @override
  AdminBrandLastSignIn signedInUtc(DateTime signedInUtc) =>
      call(signedInUtc: signedInUtc);

  @override
  AdminBrandLastSignIn fullName(String fullName) => call(fullName: fullName);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandLastSignIn(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandLastSignIn(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandLastSignIn call({
    Object? signedInUtc = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandLastSignIn(
      signedInUtc:
          signedInUtc == const $CopyWithPlaceholder() || signedInUtc == null
          ? _value.signedInUtc
          // ignore: cast_nullable_to_non_nullable
          : signedInUtc as DateTime,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
    );
  }
}

extension $AdminBrandLastSignInCopyWith on AdminBrandLastSignIn {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandLastSignIn.copyWith(...)` or `instanceOfAdminBrandLastSignIn.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandLastSignInCWProxy get copyWith =>
      _$AdminBrandLastSignInCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandLastSignIn _$AdminBrandLastSignInFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandLastSignIn', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['signedInUtc', 'fullName']);
  final val = AdminBrandLastSignIn(
    signedInUtc: $checkedConvert(
      'signedInUtc',
      (v) => DateTime.parse(v as String),
    ),
    fullName: $checkedConvert('fullName', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandLastSignInToJson(
  AdminBrandLastSignIn instance,
) => <String, dynamic>{
  'signedInUtc': instance.signedInUtc.toIso8601String(),
  'fullName': instance.fullName,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_launch_notification_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicLaunchNotificationCreateCWProxy {
  PublicLaunchNotificationCreate email(String email);

  PublicLaunchNotificationCreate consent(bool consent);

  PublicLaunchNotificationCreate consentVersion(String? consentVersion);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicLaunchNotificationCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicLaunchNotificationCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicLaunchNotificationCreate call({
    String email,
    bool consent,
    String? consentVersion,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicLaunchNotificationCreate.copyWith(...)` or call `instanceOfPublicLaunchNotificationCreate.copyWith.fieldName(value)` for a single field.
class _$PublicLaunchNotificationCreateCWProxyImpl
    implements _$PublicLaunchNotificationCreateCWProxy {
  const _$PublicLaunchNotificationCreateCWProxyImpl(this._value);

  final PublicLaunchNotificationCreate _value;

  @override
  PublicLaunchNotificationCreate email(String email) => call(email: email);

  @override
  PublicLaunchNotificationCreate consent(bool consent) =>
      call(consent: consent);

  @override
  PublicLaunchNotificationCreate consentVersion(String? consentVersion) =>
      call(consentVersion: consentVersion);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicLaunchNotificationCreate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicLaunchNotificationCreate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicLaunchNotificationCreate call({
    Object? email = const $CopyWithPlaceholder(),
    Object? consent = const $CopyWithPlaceholder(),
    Object? consentVersion = const $CopyWithPlaceholder(),
  }) {
    return PublicLaunchNotificationCreate(
      email: email == const $CopyWithPlaceholder() || email == null
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      consent: consent == const $CopyWithPlaceholder() || consent == null
          ? _value.consent
          // ignore: cast_nullable_to_non_nullable
          : consent as bool,
      consentVersion: consentVersion == const $CopyWithPlaceholder()
          ? _value.consentVersion
          // ignore: cast_nullable_to_non_nullable
          : consentVersion as String?,
    );
  }
}

extension $PublicLaunchNotificationCreateCopyWith
    on PublicLaunchNotificationCreate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicLaunchNotificationCreate.copyWith(...)` or `instanceOfPublicLaunchNotificationCreate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicLaunchNotificationCreateCWProxy get copyWith =>
      _$PublicLaunchNotificationCreateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicLaunchNotificationCreate _$PublicLaunchNotificationCreateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicLaunchNotificationCreate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['email', 'consent']);
  final val = PublicLaunchNotificationCreate(
    email: $checkedConvert('email', (v) => v as String),
    consent: $checkedConvert('consent', (v) => v as bool),
    consentVersion: $checkedConvert('consentVersion', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PublicLaunchNotificationCreateToJson(
  PublicLaunchNotificationCreate instance,
) => <String, dynamic>{
  'email': instance.email,
  'consent': instance.consent,
  'consentVersion': ?instance.consentVersion,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_launch_notification_create.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicLaunchNotificationCreateCWProxy {
  PublicLaunchNotificationCreate email(String email);

  PublicLaunchNotificationCreate consent(bool consent);

  PublicLaunchNotificationCreate consentVersion(String? consentVersion);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicLaunchNotificationCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicLaunchNotificationCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicLaunchNotificationCreate call({
    String email,
    bool consent,
    String? consentVersion,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicLaunchNotificationCreate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicLaunchNotificationCreate.copyWith.fieldName(...)`
class _$PublicLaunchNotificationCreateCWProxyImpl
    implements _$PublicLaunchNotificationCreateCWProxy {
  const _$PublicLaunchNotificationCreateCWProxyImpl(this._value);

  final PublicLaunchNotificationCreate _value;

  @override
  PublicLaunchNotificationCreate email(String email) => this(email: email);

  @override
  PublicLaunchNotificationCreate consent(bool consent) =>
      this(consent: consent);

  @override
  PublicLaunchNotificationCreate consentVersion(String? consentVersion) =>
      this(consentVersion: consentVersion);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicLaunchNotificationCreate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicLaunchNotificationCreate(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicLaunchNotificationCreate call({
    Object? email = const $CopyWithPlaceholder(),
    Object? consent = const $CopyWithPlaceholder(),
    Object? consentVersion = const $CopyWithPlaceholder(),
  }) {
    return PublicLaunchNotificationCreate(
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String,
      consent: consent == const $CopyWithPlaceholder()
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
  /// Returns a callable class that can be used as follows: `instanceOfPublicLaunchNotificationCreate.copyWith(...)` or like so:`instanceOfPublicLaunchNotificationCreate.copyWith.fieldName(...)`.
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

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_registration.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DeviceRegistrationCWProxy {
  DeviceRegistration platform(DevicePlatform platform);

  DeviceRegistration pushToken(String pushToken);

  DeviceRegistration appVersion(String appVersion);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DeviceRegistration(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DeviceRegistration(...).copyWith(id: 12, name: "My name")
  /// ```
  DeviceRegistration call({
    DevicePlatform platform,
    String pushToken,
    String appVersion,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDeviceRegistration.copyWith(...)` or call `instanceOfDeviceRegistration.copyWith.fieldName(value)` for a single field.
class _$DeviceRegistrationCWProxyImpl implements _$DeviceRegistrationCWProxy {
  const _$DeviceRegistrationCWProxyImpl(this._value);

  final DeviceRegistration _value;

  @override
  DeviceRegistration platform(DevicePlatform platform) =>
      call(platform: platform);

  @override
  DeviceRegistration pushToken(String pushToken) => call(pushToken: pushToken);

  @override
  DeviceRegistration appVersion(String appVersion) =>
      call(appVersion: appVersion);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DeviceRegistration(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DeviceRegistration(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DeviceRegistration call({
    Object? platform = const $CopyWithPlaceholder(),
    Object? pushToken = const $CopyWithPlaceholder(),
    Object? appVersion = const $CopyWithPlaceholder(),
  }) {
    return DeviceRegistration(
      platform: platform == const $CopyWithPlaceholder() || platform == null
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as DevicePlatform,
      pushToken: pushToken == const $CopyWithPlaceholder() || pushToken == null
          ? _value.pushToken
          // ignore: cast_nullable_to_non_nullable
          : pushToken as String,
      appVersion:
          appVersion == const $CopyWithPlaceholder() || appVersion == null
          ? _value.appVersion
          // ignore: cast_nullable_to_non_nullable
          : appVersion as String,
    );
  }
}

extension $DeviceRegistrationCopyWith on DeviceRegistration {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDeviceRegistration.copyWith(...)` or `instanceOfDeviceRegistration.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DeviceRegistrationCWProxy get copyWith =>
      _$DeviceRegistrationCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeviceRegistration _$DeviceRegistrationFromJson(Map<String, dynamic> json) =>
    $checkedCreate('DeviceRegistration', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['platform', 'pushToken', 'appVersion'],
      );
      final val = DeviceRegistration(
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(
            _$DevicePlatformEnumMap,
            v,
            unknownValue: DevicePlatform.unknownDefaultOpenApi,
          ),
        ),
        pushToken: $checkedConvert('pushToken', (v) => v as String),
        appVersion: $checkedConvert('appVersion', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$DeviceRegistrationToJson(DeviceRegistration instance) =>
    <String, dynamic>{
      'platform': _$DevicePlatformEnumMap[instance.platform]!,
      'pushToken': instance.pushToken,
      'appVersion': instance.appVersion,
    };

const _$DevicePlatformEnumMap = {
  DevicePlatform.iOS: 'iOS',
  DevicePlatform.android: 'Android',
  DevicePlatform.unknownDefaultOpenApi: 'unknown_default_open_api',
};

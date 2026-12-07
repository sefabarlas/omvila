// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'registered_device.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RegisteredDeviceCWProxy {
  RegisteredDevice deviceId(String deviceId);

  RegisteredDevice platform(DevicePlatform platform);

  RegisteredDevice lastSeenUtc(DateTime lastSeenUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RegisteredDevice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RegisteredDevice(...).copyWith(id: 12, name: "My name")
  /// ```
  RegisteredDevice call({
    String deviceId,
    DevicePlatform platform,
    DateTime lastSeenUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRegisteredDevice.copyWith(...)` or call `instanceOfRegisteredDevice.copyWith.fieldName(value)` for a single field.
class _$RegisteredDeviceCWProxyImpl implements _$RegisteredDeviceCWProxy {
  const _$RegisteredDeviceCWProxyImpl(this._value);

  final RegisteredDevice _value;

  @override
  RegisteredDevice deviceId(String deviceId) => call(deviceId: deviceId);

  @override
  RegisteredDevice platform(DevicePlatform platform) =>
      call(platform: platform);

  @override
  RegisteredDevice lastSeenUtc(DateTime lastSeenUtc) =>
      call(lastSeenUtc: lastSeenUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RegisteredDevice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RegisteredDevice(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RegisteredDevice call({
    Object? deviceId = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? lastSeenUtc = const $CopyWithPlaceholder(),
  }) {
    return RegisteredDevice(
      deviceId: deviceId == const $CopyWithPlaceholder() || deviceId == null
          ? _value.deviceId
          // ignore: cast_nullable_to_non_nullable
          : deviceId as String,
      platform: platform == const $CopyWithPlaceholder() || platform == null
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as DevicePlatform,
      lastSeenUtc:
          lastSeenUtc == const $CopyWithPlaceholder() || lastSeenUtc == null
          ? _value.lastSeenUtc
          // ignore: cast_nullable_to_non_nullable
          : lastSeenUtc as DateTime,
    );
  }
}

extension $RegisteredDeviceCopyWith on RegisteredDevice {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRegisteredDevice.copyWith(...)` or `instanceOfRegisteredDevice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RegisteredDeviceCWProxy get copyWith => _$RegisteredDeviceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RegisteredDevice _$RegisteredDeviceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RegisteredDevice', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['deviceId', 'platform', 'lastSeenUtc'],
      );
      final val = RegisteredDevice(
        deviceId: $checkedConvert('deviceId', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(
            _$DevicePlatformEnumMap,
            v,
            unknownValue: DevicePlatform.unknownDefaultOpenApi,
          ),
        ),
        lastSeenUtc: $checkedConvert(
          'lastSeenUtc',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RegisteredDeviceToJson(RegisteredDevice instance) =>
    <String, dynamic>{
      'deviceId': instance.deviceId,
      'platform': _$DevicePlatformEnumMap[instance.platform]!,
      'lastSeenUtc': instance.lastSeenUtc.toIso8601String(),
    };

const _$DevicePlatformEnumMap = {
  DevicePlatform.iOS: 'iOS',
  DevicePlatform.android: 'Android',
  DevicePlatform.unknownDefaultOpenApi: 'unknown_default_open_api',
};

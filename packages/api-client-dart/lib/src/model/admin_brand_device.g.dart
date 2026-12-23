// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_device.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandDeviceCWProxy {
  AdminBrandDevice fullName(String fullName);

  AdminBrandDevice platform(DevicePlatform platform);

  AdminBrandDevice appVersion(String appVersion);

  AdminBrandDevice lastSeenUtc(DateTime lastSeenUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandDevice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandDevice(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandDevice call({
    String fullName,
    DevicePlatform platform,
    String appVersion,
    DateTime lastSeenUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandDevice.copyWith(...)` or call `instanceOfAdminBrandDevice.copyWith.fieldName(value)` for a single field.
class _$AdminBrandDeviceCWProxyImpl implements _$AdminBrandDeviceCWProxy {
  const _$AdminBrandDeviceCWProxyImpl(this._value);

  final AdminBrandDevice _value;

  @override
  AdminBrandDevice fullName(String fullName) => call(fullName: fullName);

  @override
  AdminBrandDevice platform(DevicePlatform platform) =>
      call(platform: platform);

  @override
  AdminBrandDevice appVersion(String appVersion) =>
      call(appVersion: appVersion);

  @override
  AdminBrandDevice lastSeenUtc(DateTime lastSeenUtc) =>
      call(lastSeenUtc: lastSeenUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandDevice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandDevice(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandDevice call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? appVersion = const $CopyWithPlaceholder(),
    Object? lastSeenUtc = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandDevice(
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      platform: platform == const $CopyWithPlaceholder() || platform == null
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as DevicePlatform,
      appVersion:
          appVersion == const $CopyWithPlaceholder() || appVersion == null
          ? _value.appVersion
          // ignore: cast_nullable_to_non_nullable
          : appVersion as String,
      lastSeenUtc:
          lastSeenUtc == const $CopyWithPlaceholder() || lastSeenUtc == null
          ? _value.lastSeenUtc
          // ignore: cast_nullable_to_non_nullable
          : lastSeenUtc as DateTime,
    );
  }
}

extension $AdminBrandDeviceCopyWith on AdminBrandDevice {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandDevice.copyWith(...)` or `instanceOfAdminBrandDevice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandDeviceCWProxy get copyWith => _$AdminBrandDeviceCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandDevice _$AdminBrandDeviceFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminBrandDevice', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'fullName',
          'platform',
          'appVersion',
          'lastSeenUtc',
        ],
      );
      final val = AdminBrandDevice(
        fullName: $checkedConvert('fullName', (v) => v as String),
        platform: $checkedConvert(
          'platform',
          (v) => $enumDecode(
            _$DevicePlatformEnumMap,
            v,
            unknownValue: DevicePlatform.unknownDefaultOpenApi,
          ),
        ),
        appVersion: $checkedConvert('appVersion', (v) => v as String),
        lastSeenUtc: $checkedConvert(
          'lastSeenUtc',
          (v) => DateTime.parse(v as String),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminBrandDeviceToJson(AdminBrandDevice instance) =>
    <String, dynamic>{
      'fullName': instance.fullName,
      'platform': _$DevicePlatformEnumMap[instance.platform]!,
      'appVersion': instance.appVersion,
      'lastSeenUtc': instance.lastSeenUtc.toIso8601String(),
    };

const _$DevicePlatformEnumMap = {
  DevicePlatform.iOS: 'iOS',
  DevicePlatform.android: 'Android',
  DevicePlatform.unknownDefaultOpenApi: 'unknown_default_open_api',
};

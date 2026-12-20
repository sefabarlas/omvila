// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_app_version_policy.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminAppVersionPolicyCWProxy {
  AdminAppVersionPolicy app(MobileApp app);

  AdminAppVersionPolicy platform(DevicePlatform platform);

  AdminAppVersionPolicy minimumVersion(String minimumVersion);

  AdminAppVersionPolicy recommendedVersion(String recommendedVersion);

  AdminAppVersionPolicy devicesBelowRecommended(int devicesBelowRecommended);

  AdminAppVersionPolicy updatedAtUtc(DateTime? updatedAtUtc);

  AdminAppVersionPolicy updatedByName(String? updatedByName);

  AdminAppVersionPolicy version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAppVersionPolicy(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAppVersionPolicy(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminAppVersionPolicy call({
    MobileApp app,
    DevicePlatform platform,
    String minimumVersion,
    String recommendedVersion,
    int devicesBelowRecommended,
    DateTime? updatedAtUtc,
    String? updatedByName,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminAppVersionPolicy.copyWith(...)` or call `instanceOfAdminAppVersionPolicy.copyWith.fieldName(value)` for a single field.
class _$AdminAppVersionPolicyCWProxyImpl
    implements _$AdminAppVersionPolicyCWProxy {
  const _$AdminAppVersionPolicyCWProxyImpl(this._value);

  final AdminAppVersionPolicy _value;

  @override
  AdminAppVersionPolicy app(MobileApp app) => call(app: app);

  @override
  AdminAppVersionPolicy platform(DevicePlatform platform) =>
      call(platform: platform);

  @override
  AdminAppVersionPolicy minimumVersion(String minimumVersion) =>
      call(minimumVersion: minimumVersion);

  @override
  AdminAppVersionPolicy recommendedVersion(String recommendedVersion) =>
      call(recommendedVersion: recommendedVersion);

  @override
  AdminAppVersionPolicy devicesBelowRecommended(int devicesBelowRecommended) =>
      call(devicesBelowRecommended: devicesBelowRecommended);

  @override
  AdminAppVersionPolicy updatedAtUtc(DateTime? updatedAtUtc) =>
      call(updatedAtUtc: updatedAtUtc);

  @override
  AdminAppVersionPolicy updatedByName(String? updatedByName) =>
      call(updatedByName: updatedByName);

  @override
  AdminAppVersionPolicy version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAppVersionPolicy(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAppVersionPolicy(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminAppVersionPolicy call({
    Object? app = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? minimumVersion = const $CopyWithPlaceholder(),
    Object? recommendedVersion = const $CopyWithPlaceholder(),
    Object? devicesBelowRecommended = const $CopyWithPlaceholder(),
    Object? updatedAtUtc = const $CopyWithPlaceholder(),
    Object? updatedByName = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return AdminAppVersionPolicy(
      app: app == const $CopyWithPlaceholder() || app == null
          ? _value.app
          // ignore: cast_nullable_to_non_nullable
          : app as MobileApp,
      platform: platform == const $CopyWithPlaceholder() || platform == null
          ? _value.platform
          // ignore: cast_nullable_to_non_nullable
          : platform as DevicePlatform,
      minimumVersion:
          minimumVersion == const $CopyWithPlaceholder() ||
              minimumVersion == null
          ? _value.minimumVersion
          // ignore: cast_nullable_to_non_nullable
          : minimumVersion as String,
      recommendedVersion:
          recommendedVersion == const $CopyWithPlaceholder() ||
              recommendedVersion == null
          ? _value.recommendedVersion
          // ignore: cast_nullable_to_non_nullable
          : recommendedVersion as String,
      devicesBelowRecommended:
          devicesBelowRecommended == const $CopyWithPlaceholder() ||
              devicesBelowRecommended == null
          ? _value.devicesBelowRecommended
          // ignore: cast_nullable_to_non_nullable
          : devicesBelowRecommended as int,
      updatedAtUtc: updatedAtUtc == const $CopyWithPlaceholder()
          ? _value.updatedAtUtc
          // ignore: cast_nullable_to_non_nullable
          : updatedAtUtc as DateTime?,
      updatedByName: updatedByName == const $CopyWithPlaceholder()
          ? _value.updatedByName
          // ignore: cast_nullable_to_non_nullable
          : updatedByName as String?,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $AdminAppVersionPolicyCopyWith on AdminAppVersionPolicy {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminAppVersionPolicy.copyWith(...)` or `instanceOfAdminAppVersionPolicy.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminAppVersionPolicyCWProxy get copyWith =>
      _$AdminAppVersionPolicyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminAppVersionPolicy _$AdminAppVersionPolicyFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminAppVersionPolicy', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'app',
      'platform',
      'minimumVersion',
      'recommendedVersion',
      'devicesBelowRecommended',
      'version',
    ],
  );
  final val = AdminAppVersionPolicy(
    app: $checkedConvert(
      'app',
      (v) => $enumDecode(
        _$MobileAppEnumMap,
        v,
        unknownValue: MobileApp.unknownDefaultOpenApi,
      ),
    ),
    platform: $checkedConvert(
      'platform',
      (v) => $enumDecode(
        _$DevicePlatformEnumMap,
        v,
        unknownValue: DevicePlatform.unknownDefaultOpenApi,
      ),
    ),
    minimumVersion: $checkedConvert('minimumVersion', (v) => v as String),
    recommendedVersion: $checkedConvert(
      'recommendedVersion',
      (v) => v as String,
    ),
    devicesBelowRecommended: $checkedConvert(
      'devicesBelowRecommended',
      (v) => (v as num).toInt(),
    ),
    updatedAtUtc: $checkedConvert(
      'updatedAtUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    updatedByName: $checkedConvert('updatedByName', (v) => v as String?),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminAppVersionPolicyToJson(
  AdminAppVersionPolicy instance,
) => <String, dynamic>{
  'app': _$MobileAppEnumMap[instance.app]!,
  'platform': _$DevicePlatformEnumMap[instance.platform]!,
  'minimumVersion': instance.minimumVersion,
  'recommendedVersion': instance.recommendedVersion,
  'devicesBelowRecommended': instance.devicesBelowRecommended,
  'updatedAtUtc': ?instance.updatedAtUtc?.toIso8601String(),
  'updatedByName': ?instance.updatedByName,
  'version': instance.version,
};

const _$MobileAppEnumMap = {
  MobileApp.customer: 'Customer',
  MobileApp.business: 'Business',
  MobileApp.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$DevicePlatformEnumMap = {
  DevicePlatform.iOS: 'iOS',
  DevicePlatform.android: 'Android',
  DevicePlatform.unknownDefaultOpenApi: 'unknown_default_open_api',
};

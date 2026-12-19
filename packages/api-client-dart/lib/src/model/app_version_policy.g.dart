// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_version_policy.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AppVersionPolicyCWProxy {
  AppVersionPolicy app(MobileApp app);

  AppVersionPolicy platform(DevicePlatform platform);

  AppVersionPolicy minimumVersion(String minimumVersion);

  AppVersionPolicy recommendedVersion(String recommendedVersion);

  AppVersionPolicy storeUrl(String storeUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppVersionPolicy(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppVersionPolicy(...).copyWith(id: 12, name: "My name")
  /// ```
  AppVersionPolicy call({
    MobileApp app,
    DevicePlatform platform,
    String minimumVersion,
    String recommendedVersion,
    String storeUrl,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAppVersionPolicy.copyWith(...)` or call `instanceOfAppVersionPolicy.copyWith.fieldName(value)` for a single field.
class _$AppVersionPolicyCWProxyImpl implements _$AppVersionPolicyCWProxy {
  const _$AppVersionPolicyCWProxyImpl(this._value);

  final AppVersionPolicy _value;

  @override
  AppVersionPolicy app(MobileApp app) => call(app: app);

  @override
  AppVersionPolicy platform(DevicePlatform platform) =>
      call(platform: platform);

  @override
  AppVersionPolicy minimumVersion(String minimumVersion) =>
      call(minimumVersion: minimumVersion);

  @override
  AppVersionPolicy recommendedVersion(String recommendedVersion) =>
      call(recommendedVersion: recommendedVersion);

  @override
  AppVersionPolicy storeUrl(String storeUrl) => call(storeUrl: storeUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppVersionPolicy(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppVersionPolicy(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AppVersionPolicy call({
    Object? app = const $CopyWithPlaceholder(),
    Object? platform = const $CopyWithPlaceholder(),
    Object? minimumVersion = const $CopyWithPlaceholder(),
    Object? recommendedVersion = const $CopyWithPlaceholder(),
    Object? storeUrl = const $CopyWithPlaceholder(),
  }) {
    return AppVersionPolicy(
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
      storeUrl: storeUrl == const $CopyWithPlaceholder() || storeUrl == null
          ? _value.storeUrl
          // ignore: cast_nullable_to_non_nullable
          : storeUrl as String,
    );
  }
}

extension $AppVersionPolicyCopyWith on AppVersionPolicy {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAppVersionPolicy.copyWith(...)` or `instanceOfAppVersionPolicy.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AppVersionPolicyCWProxy get copyWith => _$AppVersionPolicyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppVersionPolicy _$AppVersionPolicyFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AppVersionPolicy', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'app',
          'platform',
          'minimumVersion',
          'recommendedVersion',
          'storeUrl',
        ],
      );
      final val = AppVersionPolicy(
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
        storeUrl: $checkedConvert('storeUrl', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AppVersionPolicyToJson(AppVersionPolicy instance) =>
    <String, dynamic>{
      'app': _$MobileAppEnumMap[instance.app]!,
      'platform': _$DevicePlatformEnumMap[instance.platform]!,
      'minimumVersion': instance.minimumVersion,
      'recommendedVersion': instance.recommendedVersion,
      'storeUrl': instance.storeUrl,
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

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_app_version_impact.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminAppVersionImpactCWProxy {
  AdminAppVersionImpact minimumVersion(String minimumVersion);

  AdminAppVersionImpact devicesBelow(int devicesBelow);

  AdminAppVersionImpact deviceWindowDays(int deviceWindowDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAppVersionImpact(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAppVersionImpact(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminAppVersionImpact call({
    String minimumVersion,
    int devicesBelow,
    int deviceWindowDays,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminAppVersionImpact.copyWith(...)` or call `instanceOfAdminAppVersionImpact.copyWith.fieldName(value)` for a single field.
class _$AdminAppVersionImpactCWProxyImpl
    implements _$AdminAppVersionImpactCWProxy {
  const _$AdminAppVersionImpactCWProxyImpl(this._value);

  final AdminAppVersionImpact _value;

  @override
  AdminAppVersionImpact minimumVersion(String minimumVersion) =>
      call(minimumVersion: minimumVersion);

  @override
  AdminAppVersionImpact devicesBelow(int devicesBelow) =>
      call(devicesBelow: devicesBelow);

  @override
  AdminAppVersionImpact deviceWindowDays(int deviceWindowDays) =>
      call(deviceWindowDays: deviceWindowDays);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminAppVersionImpact(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminAppVersionImpact(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminAppVersionImpact call({
    Object? minimumVersion = const $CopyWithPlaceholder(),
    Object? devicesBelow = const $CopyWithPlaceholder(),
    Object? deviceWindowDays = const $CopyWithPlaceholder(),
  }) {
    return AdminAppVersionImpact(
      minimumVersion:
          minimumVersion == const $CopyWithPlaceholder() ||
              minimumVersion == null
          ? _value.minimumVersion
          // ignore: cast_nullable_to_non_nullable
          : minimumVersion as String,
      devicesBelow:
          devicesBelow == const $CopyWithPlaceholder() || devicesBelow == null
          ? _value.devicesBelow
          // ignore: cast_nullable_to_non_nullable
          : devicesBelow as int,
      deviceWindowDays:
          deviceWindowDays == const $CopyWithPlaceholder() ||
              deviceWindowDays == null
          ? _value.deviceWindowDays
          // ignore: cast_nullable_to_non_nullable
          : deviceWindowDays as int,
    );
  }
}

extension $AdminAppVersionImpactCopyWith on AdminAppVersionImpact {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminAppVersionImpact.copyWith(...)` or `instanceOfAdminAppVersionImpact.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminAppVersionImpactCWProxy get copyWith =>
      _$AdminAppVersionImpactCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminAppVersionImpact _$AdminAppVersionImpactFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminAppVersionImpact', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['minimumVersion', 'devicesBelow', 'deviceWindowDays'],
  );
  final val = AdminAppVersionImpact(
    minimumVersion: $checkedConvert('minimumVersion', (v) => v as String),
    devicesBelow: $checkedConvert('devicesBelow', (v) => (v as num).toInt()),
    deviceWindowDays: $checkedConvert(
      'deviceWindowDays',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminAppVersionImpactToJson(
  AdminAppVersionImpact instance,
) => <String, dynamic>{
  'minimumVersion': instance.minimumVersion,
  'devicesBelow': instance.devicesBelow,
  'deviceWindowDays': instance.deviceWindowDays,
};

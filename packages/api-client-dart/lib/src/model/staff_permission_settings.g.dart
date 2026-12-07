// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_permission_settings.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StaffPermissionSettingsCWProxy {
  StaffPermissionSettings staffCanCancelOwnAppointments(
    bool staffCanCancelOwnAppointments,
  );

  StaffPermissionSettings staffCanMarkDeposit(bool staffCanMarkDeposit);

  StaffPermissionSettings version(String version);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StaffPermissionSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StaffPermissionSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  StaffPermissionSettings call({
    bool staffCanCancelOwnAppointments,
    bool staffCanMarkDeposit,
    String version,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStaffPermissionSettings.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStaffPermissionSettings.copyWith.fieldName(...)`
class _$StaffPermissionSettingsCWProxyImpl
    implements _$StaffPermissionSettingsCWProxy {
  const _$StaffPermissionSettingsCWProxyImpl(this._value);

  final StaffPermissionSettings _value;

  @override
  StaffPermissionSettings staffCanCancelOwnAppointments(
    bool staffCanCancelOwnAppointments,
  ) => this(staffCanCancelOwnAppointments: staffCanCancelOwnAppointments);

  @override
  StaffPermissionSettings staffCanMarkDeposit(bool staffCanMarkDeposit) =>
      this(staffCanMarkDeposit: staffCanMarkDeposit);

  @override
  StaffPermissionSettings version(String version) => this(version: version);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StaffPermissionSettings(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StaffPermissionSettings(...).copyWith(id: 12, name: "My name")
  /// ````
  StaffPermissionSettings call({
    Object? staffCanCancelOwnAppointments = const $CopyWithPlaceholder(),
    Object? staffCanMarkDeposit = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return StaffPermissionSettings(
      staffCanCancelOwnAppointments:
          staffCanCancelOwnAppointments == const $CopyWithPlaceholder()
          ? _value.staffCanCancelOwnAppointments
          // ignore: cast_nullable_to_non_nullable
          : staffCanCancelOwnAppointments as bool,
      staffCanMarkDeposit: staffCanMarkDeposit == const $CopyWithPlaceholder()
          ? _value.staffCanMarkDeposit
          // ignore: cast_nullable_to_non_nullable
          : staffCanMarkDeposit as bool,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $StaffPermissionSettingsCopyWith on StaffPermissionSettings {
  /// Returns a callable class that can be used as follows: `instanceOfStaffPermissionSettings.copyWith(...)` or like so:`instanceOfStaffPermissionSettings.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StaffPermissionSettingsCWProxy get copyWith =>
      _$StaffPermissionSettingsCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StaffPermissionSettings _$StaffPermissionSettingsFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StaffPermissionSettings', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'staffCanCancelOwnAppointments',
      'staffCanMarkDeposit',
      'version',
    ],
  );
  final val = StaffPermissionSettings(
    staffCanCancelOwnAppointments: $checkedConvert(
      'staffCanCancelOwnAppointments',
      (v) => v as bool,
    ),
    staffCanMarkDeposit: $checkedConvert(
      'staffCanMarkDeposit',
      (v) => v as bool,
    ),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$StaffPermissionSettingsToJson(
  StaffPermissionSettings instance,
) => <String, dynamic>{
  'staffCanCancelOwnAppointments': instance.staffCanCancelOwnAppointments,
  'staffCanMarkDeposit': instance.staffCanMarkDeposit,
  'version': instance.version,
};

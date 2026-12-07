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

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffPermissionSettings(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffPermissionSettings(...).copyWith(id: 12, name: "My name")
  /// ```
  StaffPermissionSettings call({
    bool staffCanCancelOwnAppointments,
    bool staffCanMarkDeposit,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStaffPermissionSettings.copyWith(...)` or call `instanceOfStaffPermissionSettings.copyWith.fieldName(value)` for a single field.
class _$StaffPermissionSettingsCWProxyImpl
    implements _$StaffPermissionSettingsCWProxy {
  const _$StaffPermissionSettingsCWProxyImpl(this._value);

  final StaffPermissionSettings _value;

  @override
  StaffPermissionSettings staffCanCancelOwnAppointments(
    bool staffCanCancelOwnAppointments,
  ) => call(staffCanCancelOwnAppointments: staffCanCancelOwnAppointments);

  @override
  StaffPermissionSettings staffCanMarkDeposit(bool staffCanMarkDeposit) =>
      call(staffCanMarkDeposit: staffCanMarkDeposit);

  @override
  StaffPermissionSettings version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffPermissionSettings(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffPermissionSettings(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StaffPermissionSettings call({
    Object? staffCanCancelOwnAppointments = const $CopyWithPlaceholder(),
    Object? staffCanMarkDeposit = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return StaffPermissionSettings(
      staffCanCancelOwnAppointments:
          staffCanCancelOwnAppointments == const $CopyWithPlaceholder() ||
              staffCanCancelOwnAppointments == null
          ? _value.staffCanCancelOwnAppointments
          // ignore: cast_nullable_to_non_nullable
          : staffCanCancelOwnAppointments as bool,
      staffCanMarkDeposit:
          staffCanMarkDeposit == const $CopyWithPlaceholder() ||
              staffCanMarkDeposit == null
          ? _value.staffCanMarkDeposit
          // ignore: cast_nullable_to_non_nullable
          : staffCanMarkDeposit as bool,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $StaffPermissionSettingsCopyWith on StaffPermissionSettings {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStaffPermissionSettings.copyWith(...)` or `instanceOfStaffPermissionSettings.copyWith.fieldName(...)`.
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

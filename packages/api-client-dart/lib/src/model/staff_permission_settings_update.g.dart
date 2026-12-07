// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_permission_settings_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StaffPermissionSettingsUpdateCWProxy {
  StaffPermissionSettingsUpdate staffCanCancelOwnAppointments(
    bool staffCanCancelOwnAppointments,
  );

  StaffPermissionSettingsUpdate staffCanMarkDeposit(bool staffCanMarkDeposit);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StaffPermissionSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StaffPermissionSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  StaffPermissionSettingsUpdate call({
    bool staffCanCancelOwnAppointments,
    bool staffCanMarkDeposit,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfStaffPermissionSettingsUpdate.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfStaffPermissionSettingsUpdate.copyWith.fieldName(...)`
class _$StaffPermissionSettingsUpdateCWProxyImpl
    implements _$StaffPermissionSettingsUpdateCWProxy {
  const _$StaffPermissionSettingsUpdateCWProxyImpl(this._value);

  final StaffPermissionSettingsUpdate _value;

  @override
  StaffPermissionSettingsUpdate staffCanCancelOwnAppointments(
    bool staffCanCancelOwnAppointments,
  ) => this(staffCanCancelOwnAppointments: staffCanCancelOwnAppointments);

  @override
  StaffPermissionSettingsUpdate staffCanMarkDeposit(bool staffCanMarkDeposit) =>
      this(staffCanMarkDeposit: staffCanMarkDeposit);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `StaffPermissionSettingsUpdate(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// StaffPermissionSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ````
  StaffPermissionSettingsUpdate call({
    Object? staffCanCancelOwnAppointments = const $CopyWithPlaceholder(),
    Object? staffCanMarkDeposit = const $CopyWithPlaceholder(),
  }) {
    return StaffPermissionSettingsUpdate(
      staffCanCancelOwnAppointments:
          staffCanCancelOwnAppointments == const $CopyWithPlaceholder()
          ? _value.staffCanCancelOwnAppointments
          // ignore: cast_nullable_to_non_nullable
          : staffCanCancelOwnAppointments as bool,
      staffCanMarkDeposit: staffCanMarkDeposit == const $CopyWithPlaceholder()
          ? _value.staffCanMarkDeposit
          // ignore: cast_nullable_to_non_nullable
          : staffCanMarkDeposit as bool,
    );
  }
}

extension $StaffPermissionSettingsUpdateCopyWith
    on StaffPermissionSettingsUpdate {
  /// Returns a callable class that can be used as follows: `instanceOfStaffPermissionSettingsUpdate.copyWith(...)` or like so:`instanceOfStaffPermissionSettingsUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StaffPermissionSettingsUpdateCWProxy get copyWith =>
      _$StaffPermissionSettingsUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StaffPermissionSettingsUpdate _$StaffPermissionSettingsUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StaffPermissionSettingsUpdate', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'staffCanCancelOwnAppointments',
      'staffCanMarkDeposit',
    ],
  );
  final val = StaffPermissionSettingsUpdate(
    staffCanCancelOwnAppointments: $checkedConvert(
      'staffCanCancelOwnAppointments',
      (v) => v as bool,
    ),
    staffCanMarkDeposit: $checkedConvert(
      'staffCanMarkDeposit',
      (v) => v as bool,
    ),
  );
  return val;
});

Map<String, dynamic> _$StaffPermissionSettingsUpdateToJson(
  StaffPermissionSettingsUpdate instance,
) => <String, dynamic>{
  'staffCanCancelOwnAppointments': instance.staffCanCancelOwnAppointments,
  'staffCanMarkDeposit': instance.staffCanMarkDeposit,
};

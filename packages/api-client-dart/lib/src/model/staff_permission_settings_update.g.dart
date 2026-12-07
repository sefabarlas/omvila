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

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffPermissionSettingsUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffPermissionSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  StaffPermissionSettingsUpdate call({
    bool staffCanCancelOwnAppointments,
    bool staffCanMarkDeposit,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStaffPermissionSettingsUpdate.copyWith(...)` or call `instanceOfStaffPermissionSettingsUpdate.copyWith.fieldName(value)` for a single field.
class _$StaffPermissionSettingsUpdateCWProxyImpl
    implements _$StaffPermissionSettingsUpdateCWProxy {
  const _$StaffPermissionSettingsUpdateCWProxyImpl(this._value);

  final StaffPermissionSettingsUpdate _value;

  @override
  StaffPermissionSettingsUpdate staffCanCancelOwnAppointments(
    bool staffCanCancelOwnAppointments,
  ) => call(staffCanCancelOwnAppointments: staffCanCancelOwnAppointments);

  @override
  StaffPermissionSettingsUpdate staffCanMarkDeposit(bool staffCanMarkDeposit) =>
      call(staffCanMarkDeposit: staffCanMarkDeposit);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffPermissionSettingsUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffPermissionSettingsUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StaffPermissionSettingsUpdate call({
    Object? staffCanCancelOwnAppointments = const $CopyWithPlaceholder(),
    Object? staffCanMarkDeposit = const $CopyWithPlaceholder(),
  }) {
    return StaffPermissionSettingsUpdate(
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
    );
  }
}

extension $StaffPermissionSettingsUpdateCopyWith
    on StaffPermissionSettingsUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStaffPermissionSettingsUpdate.copyWith(...)` or `instanceOfStaffPermissionSettingsUpdate.copyWith.fieldName(...)`.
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

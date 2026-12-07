// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_detail_all_of_working_hours.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StaffDetailAllOfWorkingHoursCWProxy {
  StaffDetailAllOfWorkingHours branchId(String branchId);

  StaffDetailAllOfWorkingHours hours(WeeklyHours hours);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffDetailAllOfWorkingHours(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffDetailAllOfWorkingHours(...).copyWith(id: 12, name: "My name")
  /// ```
  StaffDetailAllOfWorkingHours call({String branchId, WeeklyHours hours});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStaffDetailAllOfWorkingHours.copyWith(...)` or call `instanceOfStaffDetailAllOfWorkingHours.copyWith.fieldName(value)` for a single field.
class _$StaffDetailAllOfWorkingHoursCWProxyImpl
    implements _$StaffDetailAllOfWorkingHoursCWProxy {
  const _$StaffDetailAllOfWorkingHoursCWProxyImpl(this._value);

  final StaffDetailAllOfWorkingHours _value;

  @override
  StaffDetailAllOfWorkingHours branchId(String branchId) =>
      call(branchId: branchId);

  @override
  StaffDetailAllOfWorkingHours hours(WeeklyHours hours) => call(hours: hours);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffDetailAllOfWorkingHours(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffDetailAllOfWorkingHours(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StaffDetailAllOfWorkingHours call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? hours = const $CopyWithPlaceholder(),
  }) {
    return StaffDetailAllOfWorkingHours(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      hours: hours == const $CopyWithPlaceholder() || hours == null
          ? _value.hours
          // ignore: cast_nullable_to_non_nullable
          : hours as WeeklyHours,
    );
  }
}

extension $StaffDetailAllOfWorkingHoursCopyWith
    on StaffDetailAllOfWorkingHours {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStaffDetailAllOfWorkingHours.copyWith(...)` or `instanceOfStaffDetailAllOfWorkingHours.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StaffDetailAllOfWorkingHoursCWProxy get copyWith =>
      _$StaffDetailAllOfWorkingHoursCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StaffDetailAllOfWorkingHours _$StaffDetailAllOfWorkingHoursFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StaffDetailAllOfWorkingHours', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['branchId', 'hours']);
  final val = StaffDetailAllOfWorkingHours(
    branchId: $checkedConvert('branchId', (v) => v as String),
    hours: $checkedConvert(
      'hours',
      (v) => WeeklyHours.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$StaffDetailAllOfWorkingHoursToJson(
  StaffDetailAllOfWorkingHours instance,
) => <String, dynamic>{
  'branchId': instance.branchId,
  'hours': instance.hours.toJson(),
};

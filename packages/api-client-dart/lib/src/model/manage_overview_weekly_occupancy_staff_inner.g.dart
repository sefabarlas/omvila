// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_overview_weekly_occupancy_staff_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageOverviewWeeklyOccupancyStaffInnerCWProxy {
  ManageOverviewWeeklyOccupancyStaffInner staffId(String staffId);

  ManageOverviewWeeklyOccupancyStaffInner staffName(String staffName);

  ManageOverviewWeeklyOccupancyStaffInner calendarColor(String calendarColor);

  ManageOverviewWeeklyOccupancyStaffInner percent(int percent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverviewWeeklyOccupancyStaffInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverviewWeeklyOccupancyStaffInner(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageOverviewWeeklyOccupancyStaffInner call({
    String staffId,
    String staffName,
    String calendarColor,
    int percent,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageOverviewWeeklyOccupancyStaffInner.copyWith(...)` or call `instanceOfManageOverviewWeeklyOccupancyStaffInner.copyWith.fieldName(value)` for a single field.
class _$ManageOverviewWeeklyOccupancyStaffInnerCWProxyImpl
    implements _$ManageOverviewWeeklyOccupancyStaffInnerCWProxy {
  const _$ManageOverviewWeeklyOccupancyStaffInnerCWProxyImpl(this._value);

  final ManageOverviewWeeklyOccupancyStaffInner _value;

  @override
  ManageOverviewWeeklyOccupancyStaffInner staffId(String staffId) =>
      call(staffId: staffId);

  @override
  ManageOverviewWeeklyOccupancyStaffInner staffName(String staffName) =>
      call(staffName: staffName);

  @override
  ManageOverviewWeeklyOccupancyStaffInner calendarColor(String calendarColor) =>
      call(calendarColor: calendarColor);

  @override
  ManageOverviewWeeklyOccupancyStaffInner percent(int percent) =>
      call(percent: percent);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverviewWeeklyOccupancyStaffInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverviewWeeklyOccupancyStaffInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageOverviewWeeklyOccupancyStaffInner call({
    Object? staffId = const $CopyWithPlaceholder(),
    Object? staffName = const $CopyWithPlaceholder(),
    Object? calendarColor = const $CopyWithPlaceholder(),
    Object? percent = const $CopyWithPlaceholder(),
  }) {
    return ManageOverviewWeeklyOccupancyStaffInner(
      staffId: staffId == const $CopyWithPlaceholder() || staffId == null
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String,
      staffName: staffName == const $CopyWithPlaceholder() || staffName == null
          ? _value.staffName
          // ignore: cast_nullable_to_non_nullable
          : staffName as String,
      calendarColor:
          calendarColor == const $CopyWithPlaceholder() || calendarColor == null
          ? _value.calendarColor
          // ignore: cast_nullable_to_non_nullable
          : calendarColor as String,
      percent: percent == const $CopyWithPlaceholder() || percent == null
          ? _value.percent
          // ignore: cast_nullable_to_non_nullable
          : percent as int,
    );
  }
}

extension $ManageOverviewWeeklyOccupancyStaffInnerCopyWith
    on ManageOverviewWeeklyOccupancyStaffInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageOverviewWeeklyOccupancyStaffInner.copyWith(...)` or `instanceOfManageOverviewWeeklyOccupancyStaffInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageOverviewWeeklyOccupancyStaffInnerCWProxy get copyWith =>
      _$ManageOverviewWeeklyOccupancyStaffInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageOverviewWeeklyOccupancyStaffInner
_$ManageOverviewWeeklyOccupancyStaffInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageOverviewWeeklyOccupancyStaffInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(
        json,
        requiredKeys: const [
          'staffId',
          'staffName',
          'calendarColor',
          'percent',
        ],
      );
      final val = ManageOverviewWeeklyOccupancyStaffInner(
        staffId: $checkedConvert('staffId', (v) => v as String),
        staffName: $checkedConvert('staffName', (v) => v as String),
        calendarColor: $checkedConvert('calendarColor', (v) => v as String),
        percent: $checkedConvert('percent', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$ManageOverviewWeeklyOccupancyStaffInnerToJson(
  ManageOverviewWeeklyOccupancyStaffInner instance,
) => <String, dynamic>{
  'staffId': instance.staffId,
  'staffName': instance.staffName,
  'calendarColor': instance.calendarColor,
  'percent': instance.percent,
};

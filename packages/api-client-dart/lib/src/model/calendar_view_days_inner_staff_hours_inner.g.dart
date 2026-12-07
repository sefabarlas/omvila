// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_view_days_inner_staff_hours_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CalendarViewDaysInnerStaffHoursInnerCWProxy {
  CalendarViewDaysInnerStaffHoursInner staffId(String staffId);

  CalendarViewDaysInnerStaffHoursInner intervals(List<TimeInterval> intervals);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CalendarViewDaysInnerStaffHoursInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CalendarViewDaysInnerStaffHoursInner(...).copyWith(id: 12, name: "My name")
  /// ```
  CalendarViewDaysInnerStaffHoursInner call({
    String staffId,
    List<TimeInterval> intervals,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCalendarViewDaysInnerStaffHoursInner.copyWith(...)` or call `instanceOfCalendarViewDaysInnerStaffHoursInner.copyWith.fieldName(value)` for a single field.
class _$CalendarViewDaysInnerStaffHoursInnerCWProxyImpl
    implements _$CalendarViewDaysInnerStaffHoursInnerCWProxy {
  const _$CalendarViewDaysInnerStaffHoursInnerCWProxyImpl(this._value);

  final CalendarViewDaysInnerStaffHoursInner _value;

  @override
  CalendarViewDaysInnerStaffHoursInner staffId(String staffId) =>
      call(staffId: staffId);

  @override
  CalendarViewDaysInnerStaffHoursInner intervals(
    List<TimeInterval> intervals,
  ) => call(intervals: intervals);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CalendarViewDaysInnerStaffHoursInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CalendarViewDaysInnerStaffHoursInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CalendarViewDaysInnerStaffHoursInner call({
    Object? staffId = const $CopyWithPlaceholder(),
    Object? intervals = const $CopyWithPlaceholder(),
  }) {
    return CalendarViewDaysInnerStaffHoursInner(
      staffId: staffId == const $CopyWithPlaceholder() || staffId == null
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String,
      intervals: intervals == const $CopyWithPlaceholder() || intervals == null
          ? _value.intervals
          // ignore: cast_nullable_to_non_nullable
          : intervals as List<TimeInterval>,
    );
  }
}

extension $CalendarViewDaysInnerStaffHoursInnerCopyWith
    on CalendarViewDaysInnerStaffHoursInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCalendarViewDaysInnerStaffHoursInner.copyWith(...)` or `instanceOfCalendarViewDaysInnerStaffHoursInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CalendarViewDaysInnerStaffHoursInnerCWProxy get copyWith =>
      _$CalendarViewDaysInnerStaffHoursInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CalendarViewDaysInnerStaffHoursInner
_$CalendarViewDaysInnerStaffHoursInnerFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CalendarViewDaysInnerStaffHoursInner', json, (
      $checkedConvert,
    ) {
      $checkKeys(json, requiredKeys: const ['staffId', 'intervals']);
      final val = CalendarViewDaysInnerStaffHoursInner(
        staffId: $checkedConvert('staffId', (v) => v as String),
        intervals: $checkedConvert(
          'intervals',
          (v) => (v as List<dynamic>)
              .map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CalendarViewDaysInnerStaffHoursInnerToJson(
  CalendarViewDaysInnerStaffHoursInner instance,
) => <String, dynamic>{
  'staffId': instance.staffId,
  'intervals': instance.intervals.map((e) => e.toJson()).toList(),
};

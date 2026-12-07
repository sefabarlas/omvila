// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_overview_weekly_occupancy.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageOverviewWeeklyOccupancyCWProxy {
  ManageOverviewWeeklyOccupancy weekStart(DateTime weekStart);

  ManageOverviewWeeklyOccupancy percent(int? percent);

  ManageOverviewWeeklyOccupancy previousWeekPercent(int? previousWeekPercent);

  ManageOverviewWeeklyOccupancy staff(
    List<ManageOverviewWeeklyOccupancyStaffInner> staff,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverviewWeeklyOccupancy(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverviewWeeklyOccupancy(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageOverviewWeeklyOccupancy call({
    DateTime weekStart,
    int? percent,
    int? previousWeekPercent,
    List<ManageOverviewWeeklyOccupancyStaffInner> staff,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageOverviewWeeklyOccupancy.copyWith(...)` or call `instanceOfManageOverviewWeeklyOccupancy.copyWith.fieldName(value)` for a single field.
class _$ManageOverviewWeeklyOccupancyCWProxyImpl
    implements _$ManageOverviewWeeklyOccupancyCWProxy {
  const _$ManageOverviewWeeklyOccupancyCWProxyImpl(this._value);

  final ManageOverviewWeeklyOccupancy _value;

  @override
  ManageOverviewWeeklyOccupancy weekStart(DateTime weekStart) =>
      call(weekStart: weekStart);

  @override
  ManageOverviewWeeklyOccupancy percent(int? percent) => call(percent: percent);

  @override
  ManageOverviewWeeklyOccupancy previousWeekPercent(int? previousWeekPercent) =>
      call(previousWeekPercent: previousWeekPercent);

  @override
  ManageOverviewWeeklyOccupancy staff(
    List<ManageOverviewWeeklyOccupancyStaffInner> staff,
  ) => call(staff: staff);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverviewWeeklyOccupancy(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverviewWeeklyOccupancy(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageOverviewWeeklyOccupancy call({
    Object? weekStart = const $CopyWithPlaceholder(),
    Object? percent = const $CopyWithPlaceholder(),
    Object? previousWeekPercent = const $CopyWithPlaceholder(),
    Object? staff = const $CopyWithPlaceholder(),
  }) {
    return ManageOverviewWeeklyOccupancy(
      weekStart: weekStart == const $CopyWithPlaceholder() || weekStart == null
          ? _value.weekStart
          // ignore: cast_nullable_to_non_nullable
          : weekStart as DateTime,
      percent: percent == const $CopyWithPlaceholder()
          ? _value.percent
          // ignore: cast_nullable_to_non_nullable
          : percent as int?,
      previousWeekPercent: previousWeekPercent == const $CopyWithPlaceholder()
          ? _value.previousWeekPercent
          // ignore: cast_nullable_to_non_nullable
          : previousWeekPercent as int?,
      staff: staff == const $CopyWithPlaceholder() || staff == null
          ? _value.staff
          // ignore: cast_nullable_to_non_nullable
          : staff as List<ManageOverviewWeeklyOccupancyStaffInner>,
    );
  }
}

extension $ManageOverviewWeeklyOccupancyCopyWith
    on ManageOverviewWeeklyOccupancy {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageOverviewWeeklyOccupancy.copyWith(...)` or `instanceOfManageOverviewWeeklyOccupancy.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageOverviewWeeklyOccupancyCWProxy get copyWith =>
      _$ManageOverviewWeeklyOccupancyCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageOverviewWeeklyOccupancy _$ManageOverviewWeeklyOccupancyFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageOverviewWeeklyOccupancy', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'weekStart',
      'percent',
      'previousWeekPercent',
      'staff',
    ],
  );
  final val = ManageOverviewWeeklyOccupancy(
    weekStart: $checkedConvert(
      'weekStart',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    percent: $checkedConvert('percent', (v) => (v as num?)?.toInt()),
    previousWeekPercent: $checkedConvert(
      'previousWeekPercent',
      (v) => (v as num?)?.toInt(),
    ),
    staff: $checkedConvert(
      'staff',
      (v) => (v as List<dynamic>)
          .map(
            (e) => ManageOverviewWeeklyOccupancyStaffInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageOverviewWeeklyOccupancyToJson(
  ManageOverviewWeeklyOccupancy instance,
) => <String, dynamic>{
  'weekStart': const DateOnlyConverter().toJson(instance.weekStart),
  'percent': instance.percent,
  'previousWeekPercent': instance.previousWeekPercent,
  'staff': instance.staff.map((e) => e.toJson()).toList(),
};

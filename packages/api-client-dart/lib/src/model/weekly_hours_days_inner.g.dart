// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_hours_days_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WeeklyHoursDaysInnerCWProxy {
  WeeklyHoursDaysInner dayOfWeek(int dayOfWeek);

  WeeklyHoursDaysInner intervals(List<TimeInterval> intervals);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WeeklyHoursDaysInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WeeklyHoursDaysInner(...).copyWith(id: 12, name: "My name")
  /// ```
  WeeklyHoursDaysInner call({int dayOfWeek, List<TimeInterval> intervals});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWeeklyHoursDaysInner.copyWith(...)` or call `instanceOfWeeklyHoursDaysInner.copyWith.fieldName(value)` for a single field.
class _$WeeklyHoursDaysInnerCWProxyImpl
    implements _$WeeklyHoursDaysInnerCWProxy {
  const _$WeeklyHoursDaysInnerCWProxyImpl(this._value);

  final WeeklyHoursDaysInner _value;

  @override
  WeeklyHoursDaysInner dayOfWeek(int dayOfWeek) => call(dayOfWeek: dayOfWeek);

  @override
  WeeklyHoursDaysInner intervals(List<TimeInterval> intervals) =>
      call(intervals: intervals);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WeeklyHoursDaysInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WeeklyHoursDaysInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WeeklyHoursDaysInner call({
    Object? dayOfWeek = const $CopyWithPlaceholder(),
    Object? intervals = const $CopyWithPlaceholder(),
  }) {
    return WeeklyHoursDaysInner(
      dayOfWeek: dayOfWeek == const $CopyWithPlaceholder() || dayOfWeek == null
          ? _value.dayOfWeek
          // ignore: cast_nullable_to_non_nullable
          : dayOfWeek as int,
      intervals: intervals == const $CopyWithPlaceholder() || intervals == null
          ? _value.intervals
          // ignore: cast_nullable_to_non_nullable
          : intervals as List<TimeInterval>,
    );
  }
}

extension $WeeklyHoursDaysInnerCopyWith on WeeklyHoursDaysInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWeeklyHoursDaysInner.copyWith(...)` or `instanceOfWeeklyHoursDaysInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WeeklyHoursDaysInnerCWProxy get copyWith =>
      _$WeeklyHoursDaysInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeeklyHoursDaysInner _$WeeklyHoursDaysInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WeeklyHoursDaysInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['dayOfWeek', 'intervals']);
  final val = WeeklyHoursDaysInner(
    dayOfWeek: $checkedConvert('dayOfWeek', (v) => (v as num).toInt()),
    intervals: $checkedConvert(
      'intervals',
      (v) => (v as List<dynamic>)
          .map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$WeeklyHoursDaysInnerToJson(
  WeeklyHoursDaysInner instance,
) => <String, dynamic>{
  'dayOfWeek': instance.dayOfWeek,
  'intervals': instance.intervals.map((e) => e.toJson()).toList(),
};

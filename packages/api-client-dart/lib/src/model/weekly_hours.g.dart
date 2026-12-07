// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'weekly_hours.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WeeklyHoursCWProxy {
  WeeklyHours days(List<WeeklyHoursDaysInner> days);

  WeeklyHours latestNextDayEnd(String? latestNextDayEnd);

  WeeklyHours version(String? version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WeeklyHours(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WeeklyHours(...).copyWith(id: 12, name: "My name")
  /// ```
  WeeklyHours call({
    List<WeeklyHoursDaysInner> days,
    String? latestNextDayEnd,
    String? version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWeeklyHours.copyWith(...)` or call `instanceOfWeeklyHours.copyWith.fieldName(value)` for a single field.
class _$WeeklyHoursCWProxyImpl implements _$WeeklyHoursCWProxy {
  const _$WeeklyHoursCWProxyImpl(this._value);

  final WeeklyHours _value;

  @override
  WeeklyHours days(List<WeeklyHoursDaysInner> days) => call(days: days);

  @override
  WeeklyHours latestNextDayEnd(String? latestNextDayEnd) =>
      call(latestNextDayEnd: latestNextDayEnd);

  @override
  WeeklyHours version(String? version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WeeklyHours(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WeeklyHours(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WeeklyHours call({
    Object? days = const $CopyWithPlaceholder(),
    Object? latestNextDayEnd = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return WeeklyHours(
      days: days == const $CopyWithPlaceholder() || days == null
          ? _value.days
          // ignore: cast_nullable_to_non_nullable
          : days as List<WeeklyHoursDaysInner>,
      latestNextDayEnd: latestNextDayEnd == const $CopyWithPlaceholder()
          ? _value.latestNextDayEnd
          // ignore: cast_nullable_to_non_nullable
          : latestNextDayEnd as String?,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String?,
    );
  }
}

extension $WeeklyHoursCopyWith on WeeklyHours {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWeeklyHours.copyWith(...)` or `instanceOfWeeklyHours.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WeeklyHoursCWProxy get copyWith => _$WeeklyHoursCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WeeklyHours _$WeeklyHoursFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('WeeklyHours', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['days']);
  final val = WeeklyHours(
    days: $checkedConvert(
      'days',
      (v) => (v as List<dynamic>)
          .map((e) => WeeklyHoursDaysInner.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    latestNextDayEnd: $checkedConvert('latestNextDayEnd', (v) => v as String?),
    version: $checkedConvert('version', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$WeeklyHoursToJson(WeeklyHours instance) =>
    <String, dynamic>{
      'days': instance.days.map((e) => e.toJson()).toList(),
      'latestNextDayEnd': ?instance.latestNextDayEnd,
      'version': ?instance.version,
    };

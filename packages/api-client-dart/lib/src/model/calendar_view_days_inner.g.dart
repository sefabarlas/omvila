// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'calendar_view_days_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CalendarViewDaysInnerCWProxy {
  CalendarViewDaysInner date(DateTime date);

  CalendarViewDaysInner isClosed(bool isClosed);

  CalendarViewDaysInner closureNote(String? closureNote);

  CalendarViewDaysInner branchIntervals(List<TimeInterval>? branchIntervals);

  CalendarViewDaysInner staffHours(
    List<CalendarViewDaysInnerStaffHoursInner> staffHours,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CalendarViewDaysInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CalendarViewDaysInner(...).copyWith(id: 12, name: "My name")
  /// ```
  CalendarViewDaysInner call({
    DateTime date,
    bool isClosed,
    String? closureNote,
    List<TimeInterval>? branchIntervals,
    List<CalendarViewDaysInnerStaffHoursInner> staffHours,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCalendarViewDaysInner.copyWith(...)` or call `instanceOfCalendarViewDaysInner.copyWith.fieldName(value)` for a single field.
class _$CalendarViewDaysInnerCWProxyImpl
    implements _$CalendarViewDaysInnerCWProxy {
  const _$CalendarViewDaysInnerCWProxyImpl(this._value);

  final CalendarViewDaysInner _value;

  @override
  CalendarViewDaysInner date(DateTime date) => call(date: date);

  @override
  CalendarViewDaysInner isClosed(bool isClosed) => call(isClosed: isClosed);

  @override
  CalendarViewDaysInner closureNote(String? closureNote) =>
      call(closureNote: closureNote);

  @override
  CalendarViewDaysInner branchIntervals(List<TimeInterval>? branchIntervals) =>
      call(branchIntervals: branchIntervals);

  @override
  CalendarViewDaysInner staffHours(
    List<CalendarViewDaysInnerStaffHoursInner> staffHours,
  ) => call(staffHours: staffHours);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CalendarViewDaysInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CalendarViewDaysInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CalendarViewDaysInner call({
    Object? date = const $CopyWithPlaceholder(),
    Object? isClosed = const $CopyWithPlaceholder(),
    Object? closureNote = const $CopyWithPlaceholder(),
    Object? branchIntervals = const $CopyWithPlaceholder(),
    Object? staffHours = const $CopyWithPlaceholder(),
  }) {
    return CalendarViewDaysInner(
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      isClosed: isClosed == const $CopyWithPlaceholder() || isClosed == null
          ? _value.isClosed
          // ignore: cast_nullable_to_non_nullable
          : isClosed as bool,
      closureNote: closureNote == const $CopyWithPlaceholder()
          ? _value.closureNote
          // ignore: cast_nullable_to_non_nullable
          : closureNote as String?,
      branchIntervals: branchIntervals == const $CopyWithPlaceholder()
          ? _value.branchIntervals
          // ignore: cast_nullable_to_non_nullable
          : branchIntervals as List<TimeInterval>?,
      staffHours:
          staffHours == const $CopyWithPlaceholder() || staffHours == null
          ? _value.staffHours
          // ignore: cast_nullable_to_non_nullable
          : staffHours as List<CalendarViewDaysInnerStaffHoursInner>,
    );
  }
}

extension $CalendarViewDaysInnerCopyWith on CalendarViewDaysInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCalendarViewDaysInner.copyWith(...)` or `instanceOfCalendarViewDaysInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CalendarViewDaysInnerCWProxy get copyWith =>
      _$CalendarViewDaysInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CalendarViewDaysInner _$CalendarViewDaysInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CalendarViewDaysInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['date', 'isClosed', 'staffHours']);
  final val = CalendarViewDaysInner(
    date: $checkedConvert(
      'date',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    isClosed: $checkedConvert('isClosed', (v) => v as bool),
    closureNote: $checkedConvert('closureNote', (v) => v as String?),
    branchIntervals: $checkedConvert(
      'branchIntervals',
      (v) => (v as List<dynamic>?)
          ?.map((e) => TimeInterval.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    staffHours: $checkedConvert(
      'staffHours',
      (v) => (v as List<dynamic>)
          .map(
            (e) => CalendarViewDaysInnerStaffHoursInner.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CalendarViewDaysInnerToJson(
  CalendarViewDaysInner instance,
) => <String, dynamic>{
  'date': const DateOnlyConverter().toJson(instance.date),
  'isClosed': instance.isClosed,
  'closureNote': ?instance.closureNote,
  'branchIntervals': ?instance.branchIntervals?.map((e) => e.toJson()).toList(),
  'staffHours': instance.staffHours.map((e) => e.toJson()).toList(),
};

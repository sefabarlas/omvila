// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'day_search_result_days_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$DaySearchResultDaysInnerCWProxy {
  DaySearchResultDaysInner date(DateTime date);

  DaySearchResultDaysInner hasAvailability(bool hasAvailability);

  DaySearchResultDaysInner isClosed(bool? isClosed);

  DaySearchResultDaysInner firstSlotUtc(DateTime? firstSlotUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DaySearchResultDaysInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DaySearchResultDaysInner(...).copyWith(id: 12, name: "My name")
  /// ```
  DaySearchResultDaysInner call({
    DateTime date,
    bool hasAvailability,
    bool? isClosed,
    DateTime? firstSlotUtc,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfDaySearchResultDaysInner.copyWith(...)` or call `instanceOfDaySearchResultDaysInner.copyWith.fieldName(value)` for a single field.
class _$DaySearchResultDaysInnerCWProxyImpl
    implements _$DaySearchResultDaysInnerCWProxy {
  const _$DaySearchResultDaysInnerCWProxyImpl(this._value);

  final DaySearchResultDaysInner _value;

  @override
  DaySearchResultDaysInner date(DateTime date) => call(date: date);

  @override
  DaySearchResultDaysInner hasAvailability(bool hasAvailability) =>
      call(hasAvailability: hasAvailability);

  @override
  DaySearchResultDaysInner isClosed(bool? isClosed) => call(isClosed: isClosed);

  @override
  DaySearchResultDaysInner firstSlotUtc(DateTime? firstSlotUtc) =>
      call(firstSlotUtc: firstSlotUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `DaySearchResultDaysInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// DaySearchResultDaysInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  DaySearchResultDaysInner call({
    Object? date = const $CopyWithPlaceholder(),
    Object? hasAvailability = const $CopyWithPlaceholder(),
    Object? isClosed = const $CopyWithPlaceholder(),
    Object? firstSlotUtc = const $CopyWithPlaceholder(),
  }) {
    return DaySearchResultDaysInner(
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      hasAvailability:
          hasAvailability == const $CopyWithPlaceholder() ||
              hasAvailability == null
          ? _value.hasAvailability
          // ignore: cast_nullable_to_non_nullable
          : hasAvailability as bool,
      isClosed: isClosed == const $CopyWithPlaceholder()
          ? _value.isClosed
          // ignore: cast_nullable_to_non_nullable
          : isClosed as bool?,
      firstSlotUtc: firstSlotUtc == const $CopyWithPlaceholder()
          ? _value.firstSlotUtc
          // ignore: cast_nullable_to_non_nullable
          : firstSlotUtc as DateTime?,
    );
  }
}

extension $DaySearchResultDaysInnerCopyWith on DaySearchResultDaysInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfDaySearchResultDaysInner.copyWith(...)` or `instanceOfDaySearchResultDaysInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$DaySearchResultDaysInnerCWProxy get copyWith =>
      _$DaySearchResultDaysInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DaySearchResultDaysInner _$DaySearchResultDaysInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('DaySearchResultDaysInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['date', 'hasAvailability']);
  final val = DaySearchResultDaysInner(
    date: $checkedConvert(
      'date',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    hasAvailability: $checkedConvert('hasAvailability', (v) => v as bool),
    isClosed: $checkedConvert('isClosed', (v) => v as bool?),
    firstSlotUtc: $checkedConvert(
      'firstSlotUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$DaySearchResultDaysInnerToJson(
  DaySearchResultDaysInner instance,
) => <String, dynamic>{
  'date': const DateOnlyConverter().toJson(instance.date),
  'hasAvailability': instance.hasAvailability,
  'isClosed': ?instance.isClosed,
  'firstSlotUtc': ?instance.firstSlotUtc?.toIso8601String(),
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot_search_result.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SlotSearchResultCWProxy {
  SlotSearchResult timeZone(String timeZone);

  SlotSearchResult date(DateTime date);

  SlotSearchResult slots(List<Slot> slots);

  SlotSearchResult unavailableTimes(List<String> unavailableTimes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotSearchResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotSearchResult(...).copyWith(id: 12, name: "My name")
  /// ```
  SlotSearchResult call({
    String timeZone,
    DateTime date,
    List<Slot> slots,
    List<String> unavailableTimes,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSlotSearchResult.copyWith(...)` or call `instanceOfSlotSearchResult.copyWith.fieldName(value)` for a single field.
class _$SlotSearchResultCWProxyImpl implements _$SlotSearchResultCWProxy {
  const _$SlotSearchResultCWProxyImpl(this._value);

  final SlotSearchResult _value;

  @override
  SlotSearchResult timeZone(String timeZone) => call(timeZone: timeZone);

  @override
  SlotSearchResult date(DateTime date) => call(date: date);

  @override
  SlotSearchResult slots(List<Slot> slots) => call(slots: slots);

  @override
  SlotSearchResult unavailableTimes(List<String> unavailableTimes) =>
      call(unavailableTimes: unavailableTimes);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SlotSearchResult(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SlotSearchResult(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SlotSearchResult call({
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? slots = const $CopyWithPlaceholder(),
    Object? unavailableTimes = const $CopyWithPlaceholder(),
  }) {
    return SlotSearchResult(
      timeZone: timeZone == const $CopyWithPlaceholder() || timeZone == null
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String,
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      slots: slots == const $CopyWithPlaceholder() || slots == null
          ? _value.slots
          // ignore: cast_nullable_to_non_nullable
          : slots as List<Slot>,
      unavailableTimes:
          unavailableTimes == const $CopyWithPlaceholder() ||
              unavailableTimes == null
          ? _value.unavailableTimes
          // ignore: cast_nullable_to_non_nullable
          : unavailableTimes as List<String>,
    );
  }
}

extension $SlotSearchResultCopyWith on SlotSearchResult {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSlotSearchResult.copyWith(...)` or `instanceOfSlotSearchResult.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SlotSearchResultCWProxy get copyWith => _$SlotSearchResultCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SlotSearchResult _$SlotSearchResultFromJson(Map<String, dynamic> json) =>
    $checkedCreate('SlotSearchResult', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['timeZone', 'date', 'slots', 'unavailableTimes'],
      );
      final val = SlotSearchResult(
        timeZone: $checkedConvert('timeZone', (v) => v as String),
        date: $checkedConvert(
          'date',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        slots: $checkedConvert(
          'slots',
          (v) => (v as List<dynamic>)
              .map((e) => Slot.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        unavailableTimes: $checkedConvert(
          'unavailableTimes',
          (v) => (v as List<dynamic>).map((e) => e as String).toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$SlotSearchResultToJson(SlotSearchResult instance) =>
    <String, dynamic>{
      'timeZone': instance.timeZone,
      'date': const DateOnlyConverter().toJson(instance.date),
      'slots': instance.slots.map((e) => e.toJson()).toList(),
      'unavailableTimes': instance.unavailableTimes,
    };

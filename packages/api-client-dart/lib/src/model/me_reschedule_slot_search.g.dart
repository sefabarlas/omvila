// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_reschedule_slot_search.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeRescheduleSlotSearchCWProxy {
  MeRescheduleSlotSearch date(DateTime date);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeRescheduleSlotSearch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeRescheduleSlotSearch(...).copyWith(id: 12, name: "My name")
  /// ```
  MeRescheduleSlotSearch call({DateTime date});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeRescheduleSlotSearch.copyWith(...)` or call `instanceOfMeRescheduleSlotSearch.copyWith.fieldName(value)` for a single field.
class _$MeRescheduleSlotSearchCWProxyImpl
    implements _$MeRescheduleSlotSearchCWProxy {
  const _$MeRescheduleSlotSearchCWProxyImpl(this._value);

  final MeRescheduleSlotSearch _value;

  @override
  MeRescheduleSlotSearch date(DateTime date) => call(date: date);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeRescheduleSlotSearch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeRescheduleSlotSearch(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeRescheduleSlotSearch call({Object? date = const $CopyWithPlaceholder()}) {
    return MeRescheduleSlotSearch(
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
    );
  }
}

extension $MeRescheduleSlotSearchCopyWith on MeRescheduleSlotSearch {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeRescheduleSlotSearch.copyWith(...)` or `instanceOfMeRescheduleSlotSearch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeRescheduleSlotSearchCWProxy get copyWith =>
      _$MeRescheduleSlotSearchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeRescheduleSlotSearch _$MeRescheduleSlotSearchFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MeRescheduleSlotSearch', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['date']);
  final val = MeRescheduleSlotSearch(
    date: $checkedConvert(
      'date',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
  );
  return val;
});

Map<String, dynamic> _$MeRescheduleSlotSearchToJson(
  MeRescheduleSlotSearch instance,
) => <String, dynamic>{'date': const DateOnlyConverter().toJson(instance.date)};

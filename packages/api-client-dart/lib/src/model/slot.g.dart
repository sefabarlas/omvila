// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'slot.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SlotCWProxy {
  Slot startUtc(DateTime startUtc);

  Slot localTime(String localTime);

  Slot endLocalTime(String? endLocalTime);

  Slot period(SlotPeriodEnum period);

  Slot items(List<SlotItemsInner> items);

  Slot total(Money total);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Slot(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Slot(...).copyWith(id: 12, name: "My name")
  /// ```
  Slot call({
    DateTime startUtc,
    String localTime,
    String? endLocalTime,
    SlotPeriodEnum period,
    List<SlotItemsInner> items,
    Money total,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSlot.copyWith(...)` or call `instanceOfSlot.copyWith.fieldName(value)` for a single field.
class _$SlotCWProxyImpl implements _$SlotCWProxy {
  const _$SlotCWProxyImpl(this._value);

  final Slot _value;

  @override
  Slot startUtc(DateTime startUtc) => call(startUtc: startUtc);

  @override
  Slot localTime(String localTime) => call(localTime: localTime);

  @override
  Slot endLocalTime(String? endLocalTime) => call(endLocalTime: endLocalTime);

  @override
  Slot period(SlotPeriodEnum period) => call(period: period);

  @override
  Slot items(List<SlotItemsInner> items) => call(items: items);

  @override
  Slot total(Money total) => call(total: total);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Slot(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Slot(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Slot call({
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? localTime = const $CopyWithPlaceholder(),
    Object? endLocalTime = const $CopyWithPlaceholder(),
    Object? period = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
  }) {
    return Slot(
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      localTime: localTime == const $CopyWithPlaceholder() || localTime == null
          ? _value.localTime
          // ignore: cast_nullable_to_non_nullable
          : localTime as String,
      endLocalTime: endLocalTime == const $CopyWithPlaceholder()
          ? _value.endLocalTime
          // ignore: cast_nullable_to_non_nullable
          : endLocalTime as String?,
      period: period == const $CopyWithPlaceholder() || period == null
          ? _value.period
          // ignore: cast_nullable_to_non_nullable
          : period as SlotPeriodEnum,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<SlotItemsInner>,
      total: total == const $CopyWithPlaceholder() || total == null
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as Money,
    );
  }
}

extension $SlotCopyWith on Slot {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSlot.copyWith(...)` or `instanceOfSlot.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SlotCWProxy get copyWith => _$SlotCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Slot _$SlotFromJson(Map<String, dynamic> json) => $checkedCreate('Slot', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const ['startUtc', 'localTime', 'period', 'items', 'total'],
  );
  final val = Slot(
    startUtc: $checkedConvert('startUtc', (v) => DateTime.parse(v as String)),
    localTime: $checkedConvert('localTime', (v) => v as String),
    endLocalTime: $checkedConvert('endLocalTime', (v) => v as String?),
    period: $checkedConvert(
      'period',
      (v) => $enumDecode(
        _$SlotPeriodEnumEnumMap,
        v,
        unknownValue: SlotPeriodEnum.unknownDefaultOpenApi,
      ),
    ),
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map((e) => SlotItemsInner.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    total: $checkedConvert(
      'total',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$SlotToJson(Slot instance) => <String, dynamic>{
  'startUtc': instance.startUtc.toIso8601String(),
  'localTime': instance.localTime,
  'endLocalTime': ?instance.endLocalTime,
  'period': _$SlotPeriodEnumEnumMap[instance.period]!,
  'items': instance.items.map((e) => e.toJson()).toList(),
  'total': instance.total.toJson(),
};

const _$SlotPeriodEnumEnumMap = {
  SlotPeriodEnum.morning: 'Morning',
  SlotPeriodEnum.afternoon: 'Afternoon',
  SlotPeriodEnum.evening: 'Evening',
  SlotPeriodEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

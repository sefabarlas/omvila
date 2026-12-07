// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commission_week_day.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CommissionWeekDayCWProxy {
  CommissionWeekDay date(DateTime date);

  CommissionWeekDay amountMinor(int amountMinor);

  CommissionWeekDay appointmentCount(int appointmentCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CommissionWeekDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CommissionWeekDay(...).copyWith(id: 12, name: "My name")
  /// ```
  CommissionWeekDay call({
    DateTime date,
    int amountMinor,
    int appointmentCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCommissionWeekDay.copyWith(...)` or call `instanceOfCommissionWeekDay.copyWith.fieldName(value)` for a single field.
class _$CommissionWeekDayCWProxyImpl implements _$CommissionWeekDayCWProxy {
  const _$CommissionWeekDayCWProxyImpl(this._value);

  final CommissionWeekDay _value;

  @override
  CommissionWeekDay date(DateTime date) => call(date: date);

  @override
  CommissionWeekDay amountMinor(int amountMinor) =>
      call(amountMinor: amountMinor);

  @override
  CommissionWeekDay appointmentCount(int appointmentCount) =>
      call(appointmentCount: appointmentCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CommissionWeekDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CommissionWeekDay(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CommissionWeekDay call({
    Object? date = const $CopyWithPlaceholder(),
    Object? amountMinor = const $CopyWithPlaceholder(),
    Object? appointmentCount = const $CopyWithPlaceholder(),
  }) {
    return CommissionWeekDay(
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      amountMinor:
          amountMinor == const $CopyWithPlaceholder() || amountMinor == null
          ? _value.amountMinor
          // ignore: cast_nullable_to_non_nullable
          : amountMinor as int,
      appointmentCount:
          appointmentCount == const $CopyWithPlaceholder() ||
              appointmentCount == null
          ? _value.appointmentCount
          // ignore: cast_nullable_to_non_nullable
          : appointmentCount as int,
    );
  }
}

extension $CommissionWeekDayCopyWith on CommissionWeekDay {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCommissionWeekDay.copyWith(...)` or `instanceOfCommissionWeekDay.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CommissionWeekDayCWProxy get copyWith =>
      _$CommissionWeekDayCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommissionWeekDay _$CommissionWeekDayFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CommissionWeekDay', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['date', 'amountMinor', 'appointmentCount'],
      );
      final val = CommissionWeekDay(
        date: $checkedConvert(
          'date',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        amountMinor: $checkedConvert('amountMinor', (v) => (v as num).toInt()),
        appointmentCount: $checkedConvert(
          'appointmentCount',
          (v) => (v as num).toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CommissionWeekDayToJson(CommissionWeekDay instance) =>
    <String, dynamic>{
      'date': const DateOnlyConverter().toJson(instance.date),
      'amountMinor': instance.amountMinor,
      'appointmentCount': instance.appointmentCount,
    };

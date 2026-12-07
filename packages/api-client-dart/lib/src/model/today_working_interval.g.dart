// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_working_interval.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TodayWorkingIntervalCWProxy {
  TodayWorkingInterval startUtc(DateTime startUtc);

  TodayWorkingInterval endUtc(DateTime endUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TodayWorkingInterval(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TodayWorkingInterval(...).copyWith(id: 12, name: "My name")
  /// ```
  TodayWorkingInterval call({DateTime startUtc, DateTime endUtc});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTodayWorkingInterval.copyWith(...)` or call `instanceOfTodayWorkingInterval.copyWith.fieldName(value)` for a single field.
class _$TodayWorkingIntervalCWProxyImpl
    implements _$TodayWorkingIntervalCWProxy {
  const _$TodayWorkingIntervalCWProxyImpl(this._value);

  final TodayWorkingInterval _value;

  @override
  TodayWorkingInterval startUtc(DateTime startUtc) => call(startUtc: startUtc);

  @override
  TodayWorkingInterval endUtc(DateTime endUtc) => call(endUtc: endUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TodayWorkingInterval(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TodayWorkingInterval(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TodayWorkingInterval call({
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? endUtc = const $CopyWithPlaceholder(),
  }) {
    return TodayWorkingInterval(
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      endUtc: endUtc == const $CopyWithPlaceholder() || endUtc == null
          ? _value.endUtc
          // ignore: cast_nullable_to_non_nullable
          : endUtc as DateTime,
    );
  }
}

extension $TodayWorkingIntervalCopyWith on TodayWorkingInterval {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTodayWorkingInterval.copyWith(...)` or `instanceOfTodayWorkingInterval.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TodayWorkingIntervalCWProxy get copyWith =>
      _$TodayWorkingIntervalCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TodayWorkingInterval _$TodayWorkingIntervalFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('TodayWorkingInterval', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['startUtc', 'endUtc']);
  final val = TodayWorkingInterval(
    startUtc: $checkedConvert('startUtc', (v) => DateTime.parse(v as String)),
    endUtc: $checkedConvert('endUtc', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$TodayWorkingIntervalToJson(
  TodayWorkingInterval instance,
) => <String, dynamic>{
  'startUtc': instance.startUtc.toIso8601String(),
  'endUtc': instance.endUtc.toIso8601String(),
};

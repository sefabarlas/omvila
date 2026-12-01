// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_working_interval.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TodayWorkingIntervalCWProxy {
  TodayWorkingInterval startUtc(DateTime startUtc);

  TodayWorkingInterval endUtc(DateTime endUtc);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TodayWorkingInterval(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TodayWorkingInterval(...).copyWith(id: 12, name: "My name")
  /// ````
  TodayWorkingInterval call({DateTime startUtc, DateTime endUtc});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfTodayWorkingInterval.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfTodayWorkingInterval.copyWith.fieldName(...)`
class _$TodayWorkingIntervalCWProxyImpl
    implements _$TodayWorkingIntervalCWProxy {
  const _$TodayWorkingIntervalCWProxyImpl(this._value);

  final TodayWorkingInterval _value;

  @override
  TodayWorkingInterval startUtc(DateTime startUtc) => this(startUtc: startUtc);

  @override
  TodayWorkingInterval endUtc(DateTime endUtc) => this(endUtc: endUtc);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `TodayWorkingInterval(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// TodayWorkingInterval(...).copyWith(id: 12, name: "My name")
  /// ````
  TodayWorkingInterval call({
    Object? startUtc = const $CopyWithPlaceholder(),
    Object? endUtc = const $CopyWithPlaceholder(),
  }) {
    return TodayWorkingInterval(
      startUtc: startUtc == const $CopyWithPlaceholder()
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
      endUtc: endUtc == const $CopyWithPlaceholder()
          ? _value.endUtc
          // ignore: cast_nullable_to_non_nullable
          : endUtc as DateTime,
    );
  }
}

extension $TodayWorkingIntervalCopyWith on TodayWorkingInterval {
  /// Returns a callable class that can be used as follows: `instanceOfTodayWorkingInterval.copyWith(...)` or like so:`instanceOfTodayWorkingInterval.copyWith.fieldName(...)`.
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

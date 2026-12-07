// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_interval.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TimeIntervalCWProxy {
  TimeInterval start(String start);

  TimeInterval end(String end);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TimeInterval(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TimeInterval(...).copyWith(id: 12, name: "My name")
  /// ```
  TimeInterval call({String start, String end});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTimeInterval.copyWith(...)` or call `instanceOfTimeInterval.copyWith.fieldName(value)` for a single field.
class _$TimeIntervalCWProxyImpl implements _$TimeIntervalCWProxy {
  const _$TimeIntervalCWProxyImpl(this._value);

  final TimeInterval _value;

  @override
  TimeInterval start(String start) => call(start: start);

  @override
  TimeInterval end(String end) => call(end: end);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TimeInterval(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TimeInterval(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TimeInterval call({
    Object? start = const $CopyWithPlaceholder(),
    Object? end = const $CopyWithPlaceholder(),
  }) {
    return TimeInterval(
      start: start == const $CopyWithPlaceholder() || start == null
          ? _value.start
          // ignore: cast_nullable_to_non_nullable
          : start as String,
      end: end == const $CopyWithPlaceholder() || end == null
          ? _value.end
          // ignore: cast_nullable_to_non_nullable
          : end as String,
    );
  }
}

extension $TimeIntervalCopyWith on TimeInterval {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTimeInterval.copyWith(...)` or `instanceOfTimeInterval.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TimeIntervalCWProxy get copyWith => _$TimeIntervalCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TimeInterval _$TimeIntervalFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TimeInterval', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['start', 'end']);
      final val = TimeInterval(
        start: $checkedConvert('start', (v) => v as String),
        end: $checkedConvert('end', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$TimeIntervalToJson(TimeInterval instance) =>
    <String, dynamic>{'start': instance.start, 'end': instance.end};

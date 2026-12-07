// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurrence_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RecurrenceRequestCWProxy {
  RecurrenceRequest frequency(RecurrenceRequestFrequencyEnum frequency);

  RecurrenceRequest intervalWeeks(
    RecurrenceRequestIntervalWeeksEnum intervalWeeks,
  );

  RecurrenceRequest endsOn(DateTime? endsOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RecurrenceRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RecurrenceRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  RecurrenceRequest call({
    RecurrenceRequestFrequencyEnum frequency,
    RecurrenceRequestIntervalWeeksEnum intervalWeeks,
    DateTime? endsOn,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRecurrenceRequest.copyWith(...)` or call `instanceOfRecurrenceRequest.copyWith.fieldName(value)` for a single field.
class _$RecurrenceRequestCWProxyImpl implements _$RecurrenceRequestCWProxy {
  const _$RecurrenceRequestCWProxyImpl(this._value);

  final RecurrenceRequest _value;

  @override
  RecurrenceRequest frequency(RecurrenceRequestFrequencyEnum frequency) =>
      call(frequency: frequency);

  @override
  RecurrenceRequest intervalWeeks(
    RecurrenceRequestIntervalWeeksEnum intervalWeeks,
  ) => call(intervalWeeks: intervalWeeks);

  @override
  RecurrenceRequest endsOn(DateTime? endsOn) => call(endsOn: endsOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RecurrenceRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RecurrenceRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RecurrenceRequest call({
    Object? frequency = const $CopyWithPlaceholder(),
    Object? intervalWeeks = const $CopyWithPlaceholder(),
    Object? endsOn = const $CopyWithPlaceholder(),
  }) {
    return RecurrenceRequest(
      frequency: frequency == const $CopyWithPlaceholder() || frequency == null
          ? _value.frequency
          // ignore: cast_nullable_to_non_nullable
          : frequency as RecurrenceRequestFrequencyEnum,
      intervalWeeks:
          intervalWeeks == const $CopyWithPlaceholder() || intervalWeeks == null
          ? _value.intervalWeeks
          // ignore: cast_nullable_to_non_nullable
          : intervalWeeks as RecurrenceRequestIntervalWeeksEnum,
      endsOn: endsOn == const $CopyWithPlaceholder()
          ? _value.endsOn
          // ignore: cast_nullable_to_non_nullable
          : endsOn as DateTime?,
    );
  }
}

extension $RecurrenceRequestCopyWith on RecurrenceRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRecurrenceRequest.copyWith(...)` or `instanceOfRecurrenceRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RecurrenceRequestCWProxy get copyWith =>
      _$RecurrenceRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RecurrenceRequest _$RecurrenceRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RecurrenceRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['frequency', 'intervalWeeks']);
      final val = RecurrenceRequest(
        frequency: $checkedConvert(
          'frequency',
          (v) => $enumDecode(
            _$RecurrenceRequestFrequencyEnumEnumMap,
            v,
            unknownValue: RecurrenceRequestFrequencyEnum.unknownDefaultOpenApi,
          ),
        ),
        intervalWeeks: $checkedConvert(
          'intervalWeeks',
          (v) => $enumDecode(
            _$RecurrenceRequestIntervalWeeksEnumEnumMap,
            v,
            unknownValue:
                RecurrenceRequestIntervalWeeksEnum.unknownDefaultOpenApi,
          ),
        ),
        endsOn: $checkedConvert(
          'endsOn',
          (v) => _$JsonConverterFromJson<String, DateTime>(
            v,
            const DateOnlyConverter().fromJson,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$RecurrenceRequestToJson(RecurrenceRequest instance) =>
    <String, dynamic>{
      'frequency': _$RecurrenceRequestFrequencyEnumEnumMap[instance.frequency]!,
      'intervalWeeks':
          _$RecurrenceRequestIntervalWeeksEnumEnumMap[instance.intervalWeeks]!,
      'endsOn': _$JsonConverterToJson<String, DateTime>(
        instance.endsOn,
        const DateOnlyConverter().toJson,
      ),
    };

const _$RecurrenceRequestFrequencyEnumEnumMap = {
  RecurrenceRequestFrequencyEnum.weekly: 'Weekly',
  RecurrenceRequestFrequencyEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

const _$RecurrenceRequestIntervalWeeksEnumEnumMap = {
  RecurrenceRequestIntervalWeeksEnum.number1: 1,
  RecurrenceRequestIntervalWeeksEnum.number2: 2,
  RecurrenceRequestIntervalWeeksEnum.number4: 4,
  RecurrenceRequestIntervalWeeksEnum.unknownDefaultOpenApi: 11184809,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

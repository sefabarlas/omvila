// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'time_off_created.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TimeOffCreatedCWProxy {
  TimeOffCreated timeOff(TimeOff timeOff);

  TimeOffCreated affectedAppointments(
    List<CalendarAppointment> affectedAppointments,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TimeOffCreated(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TimeOffCreated(...).copyWith(id: 12, name: "My name")
  /// ```
  TimeOffCreated call({
    TimeOff timeOff,
    List<CalendarAppointment> affectedAppointments,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTimeOffCreated.copyWith(...)` or call `instanceOfTimeOffCreated.copyWith.fieldName(value)` for a single field.
class _$TimeOffCreatedCWProxyImpl implements _$TimeOffCreatedCWProxy {
  const _$TimeOffCreatedCWProxyImpl(this._value);

  final TimeOffCreated _value;

  @override
  TimeOffCreated timeOff(TimeOff timeOff) => call(timeOff: timeOff);

  @override
  TimeOffCreated affectedAppointments(
    List<CalendarAppointment> affectedAppointments,
  ) => call(affectedAppointments: affectedAppointments);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TimeOffCreated(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TimeOffCreated(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TimeOffCreated call({
    Object? timeOff = const $CopyWithPlaceholder(),
    Object? affectedAppointments = const $CopyWithPlaceholder(),
  }) {
    return TimeOffCreated(
      timeOff: timeOff == const $CopyWithPlaceholder() || timeOff == null
          ? _value.timeOff
          // ignore: cast_nullable_to_non_nullable
          : timeOff as TimeOff,
      affectedAppointments:
          affectedAppointments == const $CopyWithPlaceholder() ||
              affectedAppointments == null
          ? _value.affectedAppointments
          // ignore: cast_nullable_to_non_nullable
          : affectedAppointments as List<CalendarAppointment>,
    );
  }
}

extension $TimeOffCreatedCopyWith on TimeOffCreated {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTimeOffCreated.copyWith(...)` or `instanceOfTimeOffCreated.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TimeOffCreatedCWProxy get copyWith => _$TimeOffCreatedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TimeOffCreated _$TimeOffCreatedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TimeOffCreated', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['timeOff', 'affectedAppointments']);
      final val = TimeOffCreated(
        timeOff: $checkedConvert(
          'timeOff',
          (v) => TimeOff.fromJson(v as Map<String, dynamic>),
        ),
        affectedAppointments: $checkedConvert(
          'affectedAppointments',
          (v) => (v as List<dynamic>)
              .map(
                (e) => CalendarAppointment.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TimeOffCreatedToJson(TimeOffCreated instance) =>
    <String, dynamic>{
      'timeOff': instance.timeOff.toJson(),
      'affectedAppointments': instance.affectedAppointments
          .map((e) => e.toJson())
          .toList(),
    };

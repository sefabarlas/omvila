// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_created.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AppointmentCreatedCWProxy {
  AppointmentCreated appointment(AppointmentDetail appointment);

  AppointmentCreated skippedOccurrences(List<DateTime> skippedOccurrences);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppointmentCreated(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppointmentCreated(...).copyWith(id: 12, name: "My name")
  /// ```
  AppointmentCreated call({
    AppointmentDetail appointment,
    List<DateTime> skippedOccurrences,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAppointmentCreated.copyWith(...)` or call `instanceOfAppointmentCreated.copyWith.fieldName(value)` for a single field.
class _$AppointmentCreatedCWProxyImpl implements _$AppointmentCreatedCWProxy {
  const _$AppointmentCreatedCWProxyImpl(this._value);

  final AppointmentCreated _value;

  @override
  AppointmentCreated appointment(AppointmentDetail appointment) =>
      call(appointment: appointment);

  @override
  AppointmentCreated skippedOccurrences(List<DateTime> skippedOccurrences) =>
      call(skippedOccurrences: skippedOccurrences);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppointmentCreated(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppointmentCreated(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AppointmentCreated call({
    Object? appointment = const $CopyWithPlaceholder(),
    Object? skippedOccurrences = const $CopyWithPlaceholder(),
  }) {
    return AppointmentCreated(
      appointment:
          appointment == const $CopyWithPlaceholder() || appointment == null
          ? _value.appointment
          // ignore: cast_nullable_to_non_nullable
          : appointment as AppointmentDetail,
      skippedOccurrences:
          skippedOccurrences == const $CopyWithPlaceholder() ||
              skippedOccurrences == null
          ? _value.skippedOccurrences
          // ignore: cast_nullable_to_non_nullable
          : skippedOccurrences as List<DateTime>,
    );
  }
}

extension $AppointmentCreatedCopyWith on AppointmentCreated {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAppointmentCreated.copyWith(...)` or `instanceOfAppointmentCreated.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AppointmentCreatedCWProxy get copyWith =>
      _$AppointmentCreatedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentCreated _$AppointmentCreatedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AppointmentCreated', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['appointment', 'skippedOccurrences'],
      );
      final val = AppointmentCreated(
        appointment: $checkedConvert(
          'appointment',
          (v) => AppointmentDetail.fromJson(v as Map<String, dynamic>),
        ),
        skippedOccurrences: $checkedConvert(
          'skippedOccurrences',
          (v) => (v as List<dynamic>)
              .map((e) => const DateOnlyConverter().fromJson(e as String))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AppointmentCreatedToJson(AppointmentCreated instance) =>
    <String, dynamic>{
      'appointment': instance.appointment.toJson(),
      'skippedOccurrences': instance.skippedOccurrences
          .map(const DateOnlyConverter().toJson)
          .toList(),
    };

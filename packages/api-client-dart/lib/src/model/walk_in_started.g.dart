// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'walk_in_started.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WalkInStartedCWProxy {
  WalkInStarted ticket(WalkInTicketView ticket);

  WalkInStarted appointment(AppointmentDetail appointment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WalkInStarted(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WalkInStarted(...).copyWith(id: 12, name: "My name")
  /// ```
  WalkInStarted call({WalkInTicketView ticket, AppointmentDetail appointment});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWalkInStarted.copyWith(...)` or call `instanceOfWalkInStarted.copyWith.fieldName(value)` for a single field.
class _$WalkInStartedCWProxyImpl implements _$WalkInStartedCWProxy {
  const _$WalkInStartedCWProxyImpl(this._value);

  final WalkInStarted _value;

  @override
  WalkInStarted ticket(WalkInTicketView ticket) => call(ticket: ticket);

  @override
  WalkInStarted appointment(AppointmentDetail appointment) =>
      call(appointment: appointment);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WalkInStarted(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WalkInStarted(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WalkInStarted call({
    Object? ticket = const $CopyWithPlaceholder(),
    Object? appointment = const $CopyWithPlaceholder(),
  }) {
    return WalkInStarted(
      ticket: ticket == const $CopyWithPlaceholder() || ticket == null
          ? _value.ticket
          // ignore: cast_nullable_to_non_nullable
          : ticket as WalkInTicketView,
      appointment:
          appointment == const $CopyWithPlaceholder() || appointment == null
          ? _value.appointment
          // ignore: cast_nullable_to_non_nullable
          : appointment as AppointmentDetail,
    );
  }
}

extension $WalkInStartedCopyWith on WalkInStarted {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWalkInStarted.copyWith(...)` or `instanceOfWalkInStarted.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WalkInStartedCWProxy get copyWith => _$WalkInStartedCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalkInStarted _$WalkInStartedFromJson(Map<String, dynamic> json) =>
    $checkedCreate('WalkInStarted', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['ticket', 'appointment']);
      final val = WalkInStarted(
        ticket: $checkedConvert(
          'ticket',
          (v) => WalkInTicketView.fromJson(v as Map<String, dynamic>),
        ),
        appointment: $checkedConvert(
          'appointment',
          (v) => AppointmentDetail.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$WalkInStartedToJson(WalkInStarted instance) =>
    <String, dynamic>{
      'ticket': instance.ticket.toJson(),
      'appointment': instance.appointment.toJson(),
    };

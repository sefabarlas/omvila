// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_reschedule_appointment_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicRescheduleAppointmentRequestCWProxy {
  PublicRescheduleAppointmentRequest startUtc(DateTime startUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicRescheduleAppointmentRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicRescheduleAppointmentRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicRescheduleAppointmentRequest call({DateTime startUtc});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicRescheduleAppointmentRequest.copyWith(...)` or call `instanceOfPublicRescheduleAppointmentRequest.copyWith.fieldName(value)` for a single field.
class _$PublicRescheduleAppointmentRequestCWProxyImpl
    implements _$PublicRescheduleAppointmentRequestCWProxy {
  const _$PublicRescheduleAppointmentRequestCWProxyImpl(this._value);

  final PublicRescheduleAppointmentRequest _value;

  @override
  PublicRescheduleAppointmentRequest startUtc(DateTime startUtc) =>
      call(startUtc: startUtc);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicRescheduleAppointmentRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicRescheduleAppointmentRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicRescheduleAppointmentRequest call({
    Object? startUtc = const $CopyWithPlaceholder(),
  }) {
    return PublicRescheduleAppointmentRequest(
      startUtc: startUtc == const $CopyWithPlaceholder() || startUtc == null
          ? _value.startUtc
          // ignore: cast_nullable_to_non_nullable
          : startUtc as DateTime,
    );
  }
}

extension $PublicRescheduleAppointmentRequestCopyWith
    on PublicRescheduleAppointmentRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicRescheduleAppointmentRequest.copyWith(...)` or `instanceOfPublicRescheduleAppointmentRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicRescheduleAppointmentRequestCWProxy get copyWith =>
      _$PublicRescheduleAppointmentRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicRescheduleAppointmentRequest _$PublicRescheduleAppointmentRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicRescheduleAppointmentRequest', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['startUtc']);
  final val = PublicRescheduleAppointmentRequest(
    startUtc: $checkedConvert('startUtc', (v) => DateTime.parse(v as String)),
  );
  return val;
});

Map<String, dynamic> _$PublicRescheduleAppointmentRequestToJson(
  PublicRescheduleAppointmentRequest instance,
) => <String, dynamic>{'startUtc': instance.startUtc.toIso8601String()};

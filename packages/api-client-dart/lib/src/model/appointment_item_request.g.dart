// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'appointment_item_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AppointmentItemRequestCWProxy {
  AppointmentItemRequest serviceId(String serviceId);

  AppointmentItemRequest staffId(String? staffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppointmentItemRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppointmentItemRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  AppointmentItemRequest call({String serviceId, String? staffId});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAppointmentItemRequest.copyWith(...)` or call `instanceOfAppointmentItemRequest.copyWith.fieldName(value)` for a single field.
class _$AppointmentItemRequestCWProxyImpl
    implements _$AppointmentItemRequestCWProxy {
  const _$AppointmentItemRequestCWProxyImpl(this._value);

  final AppointmentItemRequest _value;

  @override
  AppointmentItemRequest serviceId(String serviceId) =>
      call(serviceId: serviceId);

  @override
  AppointmentItemRequest staffId(String? staffId) => call(staffId: staffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AppointmentItemRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AppointmentItemRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AppointmentItemRequest call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? staffId = const $CopyWithPlaceholder(),
  }) {
    return AppointmentItemRequest(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      staffId: staffId == const $CopyWithPlaceholder()
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String?,
    );
  }
}

extension $AppointmentItemRequestCopyWith on AppointmentItemRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAppointmentItemRequest.copyWith(...)` or `instanceOfAppointmentItemRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AppointmentItemRequestCWProxy get copyWith =>
      _$AppointmentItemRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppointmentItemRequest _$AppointmentItemRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AppointmentItemRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['serviceId']);
  final val = AppointmentItemRequest(
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    staffId: $checkedConvert('staffId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$AppointmentItemRequestToJson(
  AppointmentItemRequest instance,
) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'staffId': instance.staffId,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_appointment_create_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageAppointmentCreateItemsInnerCWProxy {
  ManageAppointmentCreateItemsInner serviceId(String serviceId);

  ManageAppointmentCreateItemsInner staffId(String? staffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageAppointmentCreateItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageAppointmentCreateItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageAppointmentCreateItemsInner call({String serviceId, String? staffId});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageAppointmentCreateItemsInner.copyWith(...)` or call `instanceOfManageAppointmentCreateItemsInner.copyWith.fieldName(value)` for a single field.
class _$ManageAppointmentCreateItemsInnerCWProxyImpl
    implements _$ManageAppointmentCreateItemsInnerCWProxy {
  const _$ManageAppointmentCreateItemsInnerCWProxyImpl(this._value);

  final ManageAppointmentCreateItemsInner _value;

  @override
  ManageAppointmentCreateItemsInner serviceId(String serviceId) =>
      call(serviceId: serviceId);

  @override
  ManageAppointmentCreateItemsInner staffId(String? staffId) =>
      call(staffId: staffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageAppointmentCreateItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageAppointmentCreateItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageAppointmentCreateItemsInner call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? staffId = const $CopyWithPlaceholder(),
  }) {
    return ManageAppointmentCreateItemsInner(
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

extension $ManageAppointmentCreateItemsInnerCopyWith
    on ManageAppointmentCreateItemsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageAppointmentCreateItemsInner.copyWith(...)` or `instanceOfManageAppointmentCreateItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageAppointmentCreateItemsInnerCWProxy get copyWith =>
      _$ManageAppointmentCreateItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageAppointmentCreateItemsInner _$ManageAppointmentCreateItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageAppointmentCreateItemsInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['serviceId', 'staffId']);
  final val = ManageAppointmentCreateItemsInner(
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    staffId: $checkedConvert('staffId', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$ManageAppointmentCreateItemsInnerToJson(
  ManageAppointmentCreateItemsInner instance,
) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'staffId': instance.staffId,
};

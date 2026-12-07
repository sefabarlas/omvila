// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_appointment_create_new_customer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageAppointmentCreateNewCustomerCWProxy {
  ManageAppointmentCreateNewCustomer fullName(String fullName);

  ManageAppointmentCreateNewCustomer phone(String phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageAppointmentCreateNewCustomer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageAppointmentCreateNewCustomer(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageAppointmentCreateNewCustomer call({String fullName, String phone});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageAppointmentCreateNewCustomer.copyWith(...)` or call `instanceOfManageAppointmentCreateNewCustomer.copyWith.fieldName(value)` for a single field.
class _$ManageAppointmentCreateNewCustomerCWProxyImpl
    implements _$ManageAppointmentCreateNewCustomerCWProxy {
  const _$ManageAppointmentCreateNewCustomerCWProxyImpl(this._value);

  final ManageAppointmentCreateNewCustomer _value;

  @override
  ManageAppointmentCreateNewCustomer fullName(String fullName) =>
      call(fullName: fullName);

  @override
  ManageAppointmentCreateNewCustomer phone(String phone) => call(phone: phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageAppointmentCreateNewCustomer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageAppointmentCreateNewCustomer(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageAppointmentCreateNewCustomer call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
  }) {
    return ManageAppointmentCreateNewCustomer(
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
    );
  }
}

extension $ManageAppointmentCreateNewCustomerCopyWith
    on ManageAppointmentCreateNewCustomer {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageAppointmentCreateNewCustomer.copyWith(...)` or `instanceOfManageAppointmentCreateNewCustomer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageAppointmentCreateNewCustomerCWProxy get copyWith =>
      _$ManageAppointmentCreateNewCustomerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageAppointmentCreateNewCustomer _$ManageAppointmentCreateNewCustomerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageAppointmentCreateNewCustomer', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['fullName', 'phone']);
  final val = ManageAppointmentCreateNewCustomer(
    fullName: $checkedConvert('fullName', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$ManageAppointmentCreateNewCustomerToJson(
  ManageAppointmentCreateNewCustomer instance,
) => <String, dynamic>{'fullName': instance.fullName, 'phone': instance.phone};

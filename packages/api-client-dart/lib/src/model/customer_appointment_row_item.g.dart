// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_appointment_row_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerAppointmentRowItemCWProxy {
  CustomerAppointmentRowItem serviceName(String serviceName);

  CustomerAppointmentRowItem fromPackage(bool fromPackage);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerAppointmentRowItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerAppointmentRowItem(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerAppointmentRowItem call({String serviceName, bool fromPackage});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerAppointmentRowItem.copyWith(...)` or call `instanceOfCustomerAppointmentRowItem.copyWith.fieldName(value)` for a single field.
class _$CustomerAppointmentRowItemCWProxyImpl
    implements _$CustomerAppointmentRowItemCWProxy {
  const _$CustomerAppointmentRowItemCWProxyImpl(this._value);

  final CustomerAppointmentRowItem _value;

  @override
  CustomerAppointmentRowItem serviceName(String serviceName) =>
      call(serviceName: serviceName);

  @override
  CustomerAppointmentRowItem fromPackage(bool fromPackage) =>
      call(fromPackage: fromPackage);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerAppointmentRowItem(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerAppointmentRowItem(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerAppointmentRowItem call({
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? fromPackage = const $CopyWithPlaceholder(),
  }) {
    return CustomerAppointmentRowItem(
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      fromPackage:
          fromPackage == const $CopyWithPlaceholder() || fromPackage == null
          ? _value.fromPackage
          // ignore: cast_nullable_to_non_nullable
          : fromPackage as bool,
    );
  }
}

extension $CustomerAppointmentRowItemCopyWith on CustomerAppointmentRowItem {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerAppointmentRowItem.copyWith(...)` or `instanceOfCustomerAppointmentRowItem.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerAppointmentRowItemCWProxy get copyWith =>
      _$CustomerAppointmentRowItemCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerAppointmentRowItem _$CustomerAppointmentRowItemFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerAppointmentRowItem', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['serviceName', 'fromPackage']);
  final val = CustomerAppointmentRowItem(
    serviceName: $checkedConvert('serviceName', (v) => v as String),
    fromPackage: $checkedConvert('fromPackage', (v) => v as bool),
  );
  return val;
});

Map<String, dynamic> _$CustomerAppointmentRowItemToJson(
  CustomerAppointmentRowItem instance,
) => <String, dynamic>{
  'serviceName': instance.serviceName,
  'fromPackage': instance.fromPackage,
};

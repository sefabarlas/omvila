// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_appointment_row_item.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerAppointmentRowItemCWProxy {
  CustomerAppointmentRowItem serviceName(String serviceName);

  CustomerAppointmentRowItem fromPackage(bool fromPackage);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustomerAppointmentRowItem(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustomerAppointmentRowItem(...).copyWith(id: 12, name: "My name")
  /// ````
  CustomerAppointmentRowItem call({String serviceName, bool fromPackage});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfCustomerAppointmentRowItem.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfCustomerAppointmentRowItem.copyWith.fieldName(...)`
class _$CustomerAppointmentRowItemCWProxyImpl
    implements _$CustomerAppointmentRowItemCWProxy {
  const _$CustomerAppointmentRowItemCWProxyImpl(this._value);

  final CustomerAppointmentRowItem _value;

  @override
  CustomerAppointmentRowItem serviceName(String serviceName) =>
      this(serviceName: serviceName);

  @override
  CustomerAppointmentRowItem fromPackage(bool fromPackage) =>
      this(fromPackage: fromPackage);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `CustomerAppointmentRowItem(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// CustomerAppointmentRowItem(...).copyWith(id: 12, name: "My name")
  /// ````
  CustomerAppointmentRowItem call({
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? fromPackage = const $CopyWithPlaceholder(),
  }) {
    return CustomerAppointmentRowItem(
      serviceName: serviceName == const $CopyWithPlaceholder()
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      fromPackage: fromPackage == const $CopyWithPlaceholder()
          ? _value.fromPackage
          // ignore: cast_nullable_to_non_nullable
          : fromPackage as bool,
    );
  }
}

extension $CustomerAppointmentRowItemCopyWith on CustomerAppointmentRowItem {
  /// Returns a callable class that can be used as follows: `instanceOfCustomerAppointmentRowItem.copyWith(...)` or like so:`instanceOfCustomerAppointmentRowItem.copyWith.fieldName(...)`.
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

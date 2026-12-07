// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_appointment_create_use_package_items_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicAppointmentCreateUsePackageItemsInnerCWProxy {
  PublicAppointmentCreateUsePackageItemsInner serviceId(String serviceId);

  PublicAppointmentCreateUsePackageItemsInner customerPackageItemId(
    String customerPackageItemId,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentCreateUsePackageItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentCreateUsePackageItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicAppointmentCreateUsePackageItemsInner call({
    String serviceId,
    String customerPackageItemId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicAppointmentCreateUsePackageItemsInner.copyWith(...)` or call `instanceOfPublicAppointmentCreateUsePackageItemsInner.copyWith.fieldName(value)` for a single field.
class _$PublicAppointmentCreateUsePackageItemsInnerCWProxyImpl
    implements _$PublicAppointmentCreateUsePackageItemsInnerCWProxy {
  const _$PublicAppointmentCreateUsePackageItemsInnerCWProxyImpl(this._value);

  final PublicAppointmentCreateUsePackageItemsInner _value;

  @override
  PublicAppointmentCreateUsePackageItemsInner serviceId(String serviceId) =>
      call(serviceId: serviceId);

  @override
  PublicAppointmentCreateUsePackageItemsInner customerPackageItemId(
    String customerPackageItemId,
  ) => call(customerPackageItemId: customerPackageItemId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentCreateUsePackageItemsInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentCreateUsePackageItemsInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicAppointmentCreateUsePackageItemsInner call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? customerPackageItemId = const $CopyWithPlaceholder(),
  }) {
    return PublicAppointmentCreateUsePackageItemsInner(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      customerPackageItemId:
          customerPackageItemId == const $CopyWithPlaceholder() ||
              customerPackageItemId == null
          ? _value.customerPackageItemId
          // ignore: cast_nullable_to_non_nullable
          : customerPackageItemId as String,
    );
  }
}

extension $PublicAppointmentCreateUsePackageItemsInnerCopyWith
    on PublicAppointmentCreateUsePackageItemsInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicAppointmentCreateUsePackageItemsInner.copyWith(...)` or `instanceOfPublicAppointmentCreateUsePackageItemsInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicAppointmentCreateUsePackageItemsInnerCWProxy get copyWith =>
      _$PublicAppointmentCreateUsePackageItemsInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicAppointmentCreateUsePackageItemsInner
_$PublicAppointmentCreateUsePackageItemsInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicAppointmentCreateUsePackageItemsInner', json, (
  $checkedConvert,
) {
  $checkKeys(json, requiredKeys: const ['serviceId', 'customerPackageItemId']);
  final val = PublicAppointmentCreateUsePackageItemsInner(
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    customerPackageItemId: $checkedConvert(
      'customerPackageItemId',
      (v) => v as String,
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicAppointmentCreateUsePackageItemsInnerToJson(
  PublicAppointmentCreateUsePackageItemsInner instance,
) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'customerPackageItemId': instance.customerPackageItemId,
};

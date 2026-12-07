// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_redemption_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageRedemptionRequestCWProxy {
  PackageRedemptionRequest appointmentItemId(String appointmentItemId);

  PackageRedemptionRequest customerPackageItemId(String customerPackageItemId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageRedemptionRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageRedemptionRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageRedemptionRequest call({
    String appointmentItemId,
    String customerPackageItemId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageRedemptionRequest.copyWith(...)` or call `instanceOfPackageRedemptionRequest.copyWith.fieldName(value)` for a single field.
class _$PackageRedemptionRequestCWProxyImpl
    implements _$PackageRedemptionRequestCWProxy {
  const _$PackageRedemptionRequestCWProxyImpl(this._value);

  final PackageRedemptionRequest _value;

  @override
  PackageRedemptionRequest appointmentItemId(String appointmentItemId) =>
      call(appointmentItemId: appointmentItemId);

  @override
  PackageRedemptionRequest customerPackageItemId(
    String customerPackageItemId,
  ) => call(customerPackageItemId: customerPackageItemId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageRedemptionRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageRedemptionRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageRedemptionRequest call({
    Object? appointmentItemId = const $CopyWithPlaceholder(),
    Object? customerPackageItemId = const $CopyWithPlaceholder(),
  }) {
    return PackageRedemptionRequest(
      appointmentItemId:
          appointmentItemId == const $CopyWithPlaceholder() ||
              appointmentItemId == null
          ? _value.appointmentItemId
          // ignore: cast_nullable_to_non_nullable
          : appointmentItemId as String,
      customerPackageItemId:
          customerPackageItemId == const $CopyWithPlaceholder() ||
              customerPackageItemId == null
          ? _value.customerPackageItemId
          // ignore: cast_nullable_to_non_nullable
          : customerPackageItemId as String,
    );
  }
}

extension $PackageRedemptionRequestCopyWith on PackageRedemptionRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageRedemptionRequest.copyWith(...)` or `instanceOfPackageRedemptionRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageRedemptionRequestCWProxy get copyWith =>
      _$PackageRedemptionRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageRedemptionRequest _$PackageRedemptionRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PackageRedemptionRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['appointmentItemId', 'customerPackageItemId'],
  );
  final val = PackageRedemptionRequest(
    appointmentItemId: $checkedConvert('appointmentItemId', (v) => v as String),
    customerPackageItemId: $checkedConvert(
      'customerPackageItemId',
      (v) => v as String,
    ),
  );
  return val;
});

Map<String, dynamic> _$PackageRedemptionRequestToJson(
  PackageRedemptionRequest instance,
) => <String, dynamic>{
  'appointmentItemId': instance.appointmentItemId,
  'customerPackageItemId': instance.customerPackageItemId,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_package_item_view.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerPackageItemViewCWProxy {
  CustomerPackageItemView customerPackageItemId(String customerPackageItemId);

  CustomerPackageItemView serviceId(String serviceId);

  CustomerPackageItemView serviceName(String serviceName);

  CustomerPackageItemView totalSessions(int totalSessions);

  CustomerPackageItemView remainingSessions(int remainingSessions);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerPackageItemView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerPackageItemView(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerPackageItemView call({
    String customerPackageItemId,
    String serviceId,
    String serviceName,
    int totalSessions,
    int remainingSessions,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerPackageItemView.copyWith(...)` or call `instanceOfCustomerPackageItemView.copyWith.fieldName(value)` for a single field.
class _$CustomerPackageItemViewCWProxyImpl
    implements _$CustomerPackageItemViewCWProxy {
  const _$CustomerPackageItemViewCWProxyImpl(this._value);

  final CustomerPackageItemView _value;

  @override
  CustomerPackageItemView customerPackageItemId(String customerPackageItemId) =>
      call(customerPackageItemId: customerPackageItemId);

  @override
  CustomerPackageItemView serviceId(String serviceId) =>
      call(serviceId: serviceId);

  @override
  CustomerPackageItemView serviceName(String serviceName) =>
      call(serviceName: serviceName);

  @override
  CustomerPackageItemView totalSessions(int totalSessions) =>
      call(totalSessions: totalSessions);

  @override
  CustomerPackageItemView remainingSessions(int remainingSessions) =>
      call(remainingSessions: remainingSessions);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerPackageItemView(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerPackageItemView(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerPackageItemView call({
    Object? customerPackageItemId = const $CopyWithPlaceholder(),
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? totalSessions = const $CopyWithPlaceholder(),
    Object? remainingSessions = const $CopyWithPlaceholder(),
  }) {
    return CustomerPackageItemView(
      customerPackageItemId:
          customerPackageItemId == const $CopyWithPlaceholder() ||
              customerPackageItemId == null
          ? _value.customerPackageItemId
          // ignore: cast_nullable_to_non_nullable
          : customerPackageItemId as String,
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      totalSessions:
          totalSessions == const $CopyWithPlaceholder() || totalSessions == null
          ? _value.totalSessions
          // ignore: cast_nullable_to_non_nullable
          : totalSessions as int,
      remainingSessions:
          remainingSessions == const $CopyWithPlaceholder() ||
              remainingSessions == null
          ? _value.remainingSessions
          // ignore: cast_nullable_to_non_nullable
          : remainingSessions as int,
    );
  }
}

extension $CustomerPackageItemViewCopyWith on CustomerPackageItemView {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerPackageItemView.copyWith(...)` or `instanceOfCustomerPackageItemView.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerPackageItemViewCWProxy get copyWith =>
      _$CustomerPackageItemViewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerPackageItemView _$CustomerPackageItemViewFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerPackageItemView', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'customerPackageItemId',
      'serviceId',
      'serviceName',
      'totalSessions',
      'remainingSessions',
    ],
  );
  final val = CustomerPackageItemView(
    customerPackageItemId: $checkedConvert(
      'customerPackageItemId',
      (v) => v as String,
    ),
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    serviceName: $checkedConvert('serviceName', (v) => v as String),
    totalSessions: $checkedConvert('totalSessions', (v) => (v as num).toInt()),
    remainingSessions: $checkedConvert(
      'remainingSessions',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerPackageItemViewToJson(
  CustomerPackageItemView instance,
) => <String, dynamic>{
  'customerPackageItemId': instance.customerPackageItemId,
  'serviceId': instance.serviceId,
  'serviceName': instance.serviceName,
  'totalSessions': instance.totalSessions,
  'remainingSessions': instance.remainingSessions,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_deletion_preview_active_packages_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerDeletionPreviewActivePackagesInnerCWProxy {
  CustomerDeletionPreviewActivePackagesInner customerPackageId(
    String customerPackageId,
  );

  CustomerDeletionPreviewActivePackagesInner packageName(String packageName);

  CustomerDeletionPreviewActivePackagesInner remainingSessions(
    int remainingSessions,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerDeletionPreviewActivePackagesInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerDeletionPreviewActivePackagesInner(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerDeletionPreviewActivePackagesInner call({
    String customerPackageId,
    String packageName,
    int remainingSessions,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerDeletionPreviewActivePackagesInner.copyWith(...)` or call `instanceOfCustomerDeletionPreviewActivePackagesInner.copyWith.fieldName(value)` for a single field.
class _$CustomerDeletionPreviewActivePackagesInnerCWProxyImpl
    implements _$CustomerDeletionPreviewActivePackagesInnerCWProxy {
  const _$CustomerDeletionPreviewActivePackagesInnerCWProxyImpl(this._value);

  final CustomerDeletionPreviewActivePackagesInner _value;

  @override
  CustomerDeletionPreviewActivePackagesInner customerPackageId(
    String customerPackageId,
  ) => call(customerPackageId: customerPackageId);

  @override
  CustomerDeletionPreviewActivePackagesInner packageName(String packageName) =>
      call(packageName: packageName);

  @override
  CustomerDeletionPreviewActivePackagesInner remainingSessions(
    int remainingSessions,
  ) => call(remainingSessions: remainingSessions);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerDeletionPreviewActivePackagesInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerDeletionPreviewActivePackagesInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerDeletionPreviewActivePackagesInner call({
    Object? customerPackageId = const $CopyWithPlaceholder(),
    Object? packageName = const $CopyWithPlaceholder(),
    Object? remainingSessions = const $CopyWithPlaceholder(),
  }) {
    return CustomerDeletionPreviewActivePackagesInner(
      customerPackageId:
          customerPackageId == const $CopyWithPlaceholder() ||
              customerPackageId == null
          ? _value.customerPackageId
          // ignore: cast_nullable_to_non_nullable
          : customerPackageId as String,
      packageName:
          packageName == const $CopyWithPlaceholder() || packageName == null
          ? _value.packageName
          // ignore: cast_nullable_to_non_nullable
          : packageName as String,
      remainingSessions:
          remainingSessions == const $CopyWithPlaceholder() ||
              remainingSessions == null
          ? _value.remainingSessions
          // ignore: cast_nullable_to_non_nullable
          : remainingSessions as int,
    );
  }
}

extension $CustomerDeletionPreviewActivePackagesInnerCopyWith
    on CustomerDeletionPreviewActivePackagesInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerDeletionPreviewActivePackagesInner.copyWith(...)` or `instanceOfCustomerDeletionPreviewActivePackagesInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerDeletionPreviewActivePackagesInnerCWProxy get copyWith =>
      _$CustomerDeletionPreviewActivePackagesInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerDeletionPreviewActivePackagesInner
_$CustomerDeletionPreviewActivePackagesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CustomerDeletionPreviewActivePackagesInner', json, (
  $checkedConvert,
) {
  $checkKeys(
    json,
    requiredKeys: const [
      'customerPackageId',
      'packageName',
      'remainingSessions',
    ],
  );
  final val = CustomerDeletionPreviewActivePackagesInner(
    customerPackageId: $checkedConvert('customerPackageId', (v) => v as String),
    packageName: $checkedConvert('packageName', (v) => v as String),
    remainingSessions: $checkedConvert(
      'remainingSessions',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$CustomerDeletionPreviewActivePackagesInnerToJson(
  CustomerDeletionPreviewActivePackagesInner instance,
) => <String, dynamic>{
  'customerPackageId': instance.customerPackageId,
  'packageName': instance.packageName,
  'remainingSessions': instance.remainingSessions,
};

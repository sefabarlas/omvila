// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_transfer_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageTransferRequestCWProxy {
  PackageTransferRequest toBrandCustomerId(String toBrandCustomerId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageTransferRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageTransferRequest call({String toBrandCustomerId});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageTransferRequest.copyWith(...)` or call `instanceOfPackageTransferRequest.copyWith.fieldName(value)` for a single field.
class _$PackageTransferRequestCWProxyImpl
    implements _$PackageTransferRequestCWProxy {
  const _$PackageTransferRequestCWProxyImpl(this._value);

  final PackageTransferRequest _value;

  @override
  PackageTransferRequest toBrandCustomerId(String toBrandCustomerId) =>
      call(toBrandCustomerId: toBrandCustomerId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageTransferRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageTransferRequest call({
    Object? toBrandCustomerId = const $CopyWithPlaceholder(),
  }) {
    return PackageTransferRequest(
      toBrandCustomerId:
          toBrandCustomerId == const $CopyWithPlaceholder() ||
              toBrandCustomerId == null
          ? _value.toBrandCustomerId
          // ignore: cast_nullable_to_non_nullable
          : toBrandCustomerId as String,
    );
  }
}

extension $PackageTransferRequestCopyWith on PackageTransferRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageTransferRequest.copyWith(...)` or `instanceOfPackageTransferRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageTransferRequestCWProxy get copyWith =>
      _$PackageTransferRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageTransferRequest _$PackageTransferRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PackageTransferRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['toBrandCustomerId']);
  final val = PackageTransferRequest(
    toBrandCustomerId: $checkedConvert('toBrandCustomerId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$PackageTransferRequestToJson(
  PackageTransferRequest instance,
) => <String, dynamic>{'toBrandCustomerId': instance.toBrandCustomerId};

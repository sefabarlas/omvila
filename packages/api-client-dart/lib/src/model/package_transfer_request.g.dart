// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_transfer_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageTransferRequestCWProxy {
  PackageTransferRequest toBrandCustomerId(String toBrandCustomerId);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PackageTransferRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PackageTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  PackageTransferRequest call({String toBrandCustomerId});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPackageTransferRequest.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPackageTransferRequest.copyWith.fieldName(...)`
class _$PackageTransferRequestCWProxyImpl
    implements _$PackageTransferRequestCWProxy {
  const _$PackageTransferRequestCWProxyImpl(this._value);

  final PackageTransferRequest _value;

  @override
  PackageTransferRequest toBrandCustomerId(String toBrandCustomerId) =>
      this(toBrandCustomerId: toBrandCustomerId);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PackageTransferRequest(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PackageTransferRequest(...).copyWith(id: 12, name: "My name")
  /// ````
  PackageTransferRequest call({
    Object? toBrandCustomerId = const $CopyWithPlaceholder(),
  }) {
    return PackageTransferRequest(
      toBrandCustomerId: toBrandCustomerId == const $CopyWithPlaceholder()
          ? _value.toBrandCustomerId
          // ignore: cast_nullable_to_non_nullable
          : toBrandCustomerId as String,
    );
  }
}

extension $PackageTransferRequestCopyWith on PackageTransferRequest {
  /// Returns a callable class that can be used as follows: `instanceOfPackageTransferRequest.copyWith(...)` or like so:`instanceOfPackageTransferRequest.copyWith.fieldName(...)`.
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

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_sale_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageSaleRequestCWProxy {
  PackageSaleRequest packageId(String packageId);

  PackageSaleRequest branchId(String branchId);

  PackageSaleRequest soldByStaffId(String soldByStaffId);

  PackageSaleRequest paymentMethod(CollectedPaymentMethod paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageSaleRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageSaleRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageSaleRequest call({
    String packageId,
    String branchId,
    String soldByStaffId,
    CollectedPaymentMethod paymentMethod,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageSaleRequest.copyWith(...)` or call `instanceOfPackageSaleRequest.copyWith.fieldName(value)` for a single field.
class _$PackageSaleRequestCWProxyImpl implements _$PackageSaleRequestCWProxy {
  const _$PackageSaleRequestCWProxyImpl(this._value);

  final PackageSaleRequest _value;

  @override
  PackageSaleRequest packageId(String packageId) => call(packageId: packageId);

  @override
  PackageSaleRequest branchId(String branchId) => call(branchId: branchId);

  @override
  PackageSaleRequest soldByStaffId(String soldByStaffId) =>
      call(soldByStaffId: soldByStaffId);

  @override
  PackageSaleRequest paymentMethod(CollectedPaymentMethod paymentMethod) =>
      call(paymentMethod: paymentMethod);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageSaleRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageSaleRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageSaleRequest call({
    Object? packageId = const $CopyWithPlaceholder(),
    Object? branchId = const $CopyWithPlaceholder(),
    Object? soldByStaffId = const $CopyWithPlaceholder(),
    Object? paymentMethod = const $CopyWithPlaceholder(),
  }) {
    return PackageSaleRequest(
      packageId: packageId == const $CopyWithPlaceholder() || packageId == null
          ? _value.packageId
          // ignore: cast_nullable_to_non_nullable
          : packageId as String,
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      soldByStaffId:
          soldByStaffId == const $CopyWithPlaceholder() || soldByStaffId == null
          ? _value.soldByStaffId
          // ignore: cast_nullable_to_non_nullable
          : soldByStaffId as String,
      paymentMethod:
          paymentMethod == const $CopyWithPlaceholder() || paymentMethod == null
          ? _value.paymentMethod
          // ignore: cast_nullable_to_non_nullable
          : paymentMethod as CollectedPaymentMethod,
    );
  }
}

extension $PackageSaleRequestCopyWith on PackageSaleRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageSaleRequest.copyWith(...)` or `instanceOfPackageSaleRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageSaleRequestCWProxy get copyWith =>
      _$PackageSaleRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageSaleRequest _$PackageSaleRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PackageSaleRequest', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'packageId',
          'branchId',
          'soldByStaffId',
          'paymentMethod',
        ],
      );
      final val = PackageSaleRequest(
        packageId: $checkedConvert('packageId', (v) => v as String),
        branchId: $checkedConvert('branchId', (v) => v as String),
        soldByStaffId: $checkedConvert('soldByStaffId', (v) => v as String),
        paymentMethod: $checkedConvert(
          'paymentMethod',
          (v) => $enumDecode(
            _$CollectedPaymentMethodEnumMap,
            v,
            unknownValue: CollectedPaymentMethod.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PackageSaleRequestToJson(PackageSaleRequest instance) =>
    <String, dynamic>{
      'packageId': instance.packageId,
      'branchId': instance.branchId,
      'soldByStaffId': instance.soldByStaffId,
      'paymentMethod': _$CollectedPaymentMethodEnumMap[instance.paymentMethod]!,
    };

const _$CollectedPaymentMethodEnumMap = {
  CollectedPaymentMethod.cash: 'Cash',
  CollectedPaymentMethod.card: 'Card',
  CollectedPaymentMethod.transfer: 'Transfer',
  CollectedPaymentMethod.unknownDefaultOpenApi: 'unknown_default_open_api',
};

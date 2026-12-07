// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credit_purchase_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreditPurchaseRequestCWProxy {
  CreditPurchaseRequest creditPackageId(String creditPackageId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CreditPurchaseRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CreditPurchaseRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  CreditPurchaseRequest call({String creditPackageId});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCreditPurchaseRequest.copyWith(...)` or call `instanceOfCreditPurchaseRequest.copyWith.fieldName(value)` for a single field.
class _$CreditPurchaseRequestCWProxyImpl
    implements _$CreditPurchaseRequestCWProxy {
  const _$CreditPurchaseRequestCWProxyImpl(this._value);

  final CreditPurchaseRequest _value;

  @override
  CreditPurchaseRequest creditPackageId(String creditPackageId) =>
      call(creditPackageId: creditPackageId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CreditPurchaseRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CreditPurchaseRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CreditPurchaseRequest call({
    Object? creditPackageId = const $CopyWithPlaceholder(),
  }) {
    return CreditPurchaseRequest(
      creditPackageId:
          creditPackageId == const $CopyWithPlaceholder() ||
              creditPackageId == null
          ? _value.creditPackageId
          // ignore: cast_nullable_to_non_nullable
          : creditPackageId as String,
    );
  }
}

extension $CreditPurchaseRequestCopyWith on CreditPurchaseRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCreditPurchaseRequest.copyWith(...)` or `instanceOfCreditPurchaseRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreditPurchaseRequestCWProxy get copyWith =>
      _$CreditPurchaseRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreditPurchaseRequest _$CreditPurchaseRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('CreditPurchaseRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['creditPackageId']);
  final val = CreditPurchaseRequest(
    creditPackageId: $checkedConvert('creditPackageId', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$CreditPurchaseRequestToJson(
  CreditPurchaseRequest instance,
) => <String, dynamic>{'creditPackageId': instance.creditPackageId};

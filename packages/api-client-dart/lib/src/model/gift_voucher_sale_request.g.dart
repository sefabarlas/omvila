// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_voucher_sale_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftVoucherSaleRequestCWProxy {
  GiftVoucherSaleRequest branchId(String branchId);

  GiftVoucherSaleRequest amount(Money amount);

  GiftVoucherSaleRequest validityDays(int validityDays);

  GiftVoucherSaleRequest paymentMethod(CollectedPaymentMethod paymentMethod);

  GiftVoucherSaleRequest purchaserCustomerId(String? purchaserCustomerId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherSaleRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherSaleRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  GiftVoucherSaleRequest call({
    String branchId,
    Money amount,
    int validityDays,
    CollectedPaymentMethod paymentMethod,
    String? purchaserCustomerId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGiftVoucherSaleRequest.copyWith(...)` or call `instanceOfGiftVoucherSaleRequest.copyWith.fieldName(value)` for a single field.
class _$GiftVoucherSaleRequestCWProxyImpl
    implements _$GiftVoucherSaleRequestCWProxy {
  const _$GiftVoucherSaleRequestCWProxyImpl(this._value);

  final GiftVoucherSaleRequest _value;

  @override
  GiftVoucherSaleRequest branchId(String branchId) => call(branchId: branchId);

  @override
  GiftVoucherSaleRequest amount(Money amount) => call(amount: amount);

  @override
  GiftVoucherSaleRequest validityDays(int validityDays) =>
      call(validityDays: validityDays);

  @override
  GiftVoucherSaleRequest paymentMethod(CollectedPaymentMethod paymentMethod) =>
      call(paymentMethod: paymentMethod);

  @override
  GiftVoucherSaleRequest purchaserCustomerId(String? purchaserCustomerId) =>
      call(purchaserCustomerId: purchaserCustomerId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherSaleRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherSaleRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GiftVoucherSaleRequest call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? validityDays = const $CopyWithPlaceholder(),
    Object? paymentMethod = const $CopyWithPlaceholder(),
    Object? purchaserCustomerId = const $CopyWithPlaceholder(),
  }) {
    return GiftVoucherSaleRequest(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      validityDays:
          validityDays == const $CopyWithPlaceholder() || validityDays == null
          ? _value.validityDays
          // ignore: cast_nullable_to_non_nullable
          : validityDays as int,
      paymentMethod:
          paymentMethod == const $CopyWithPlaceholder() || paymentMethod == null
          ? _value.paymentMethod
          // ignore: cast_nullable_to_non_nullable
          : paymentMethod as CollectedPaymentMethod,
      purchaserCustomerId: purchaserCustomerId == const $CopyWithPlaceholder()
          ? _value.purchaserCustomerId
          // ignore: cast_nullable_to_non_nullable
          : purchaserCustomerId as String?,
    );
  }
}

extension $GiftVoucherSaleRequestCopyWith on GiftVoucherSaleRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGiftVoucherSaleRequest.copyWith(...)` or `instanceOfGiftVoucherSaleRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftVoucherSaleRequestCWProxy get copyWith =>
      _$GiftVoucherSaleRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftVoucherSaleRequest _$GiftVoucherSaleRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GiftVoucherSaleRequest', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['branchId', 'amount', 'validityDays', 'paymentMethod'],
  );
  final val = GiftVoucherSaleRequest(
    branchId: $checkedConvert('branchId', (v) => v as String),
    amount: $checkedConvert(
      'amount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    validityDays: $checkedConvert('validityDays', (v) => (v as num).toInt()),
    paymentMethod: $checkedConvert(
      'paymentMethod',
      (v) => $enumDecode(
        _$CollectedPaymentMethodEnumMap,
        v,
        unknownValue: CollectedPaymentMethod.unknownDefaultOpenApi,
      ),
    ),
    purchaserCustomerId: $checkedConvert(
      'purchaserCustomerId',
      (v) => v as String?,
    ),
  );
  return val;
});

Map<String, dynamic> _$GiftVoucherSaleRequestToJson(
  GiftVoucherSaleRequest instance,
) => <String, dynamic>{
  'branchId': instance.branchId,
  'amount': instance.amount.toJson(),
  'validityDays': instance.validityDays,
  'paymentMethod': _$CollectedPaymentMethodEnumMap[instance.paymentMethod]!,
  'purchaserCustomerId': instance.purchaserCustomerId,
};

const _$CollectedPaymentMethodEnumMap = {
  CollectedPaymentMethod.cash: 'Cash',
  CollectedPaymentMethod.card: 'Card',
  CollectedPaymentMethod.transfer: 'Transfer',
  CollectedPaymentMethod.unknownDefaultOpenApi: 'unknown_default_open_api',
};

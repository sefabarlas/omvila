// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_voucher_redemption_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftVoucherRedemptionRequestCWProxy {
  GiftVoucherRedemptionRequest giftVoucherId(String giftVoucherId);

  GiftVoucherRedemptionRequest amount(Money amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherRedemptionRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherRedemptionRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  GiftVoucherRedemptionRequest call({String giftVoucherId, Money amount});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGiftVoucherRedemptionRequest.copyWith(...)` or call `instanceOfGiftVoucherRedemptionRequest.copyWith.fieldName(value)` for a single field.
class _$GiftVoucherRedemptionRequestCWProxyImpl
    implements _$GiftVoucherRedemptionRequestCWProxy {
  const _$GiftVoucherRedemptionRequestCWProxyImpl(this._value);

  final GiftVoucherRedemptionRequest _value;

  @override
  GiftVoucherRedemptionRequest giftVoucherId(String giftVoucherId) =>
      call(giftVoucherId: giftVoucherId);

  @override
  GiftVoucherRedemptionRequest amount(Money amount) => call(amount: amount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherRedemptionRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherRedemptionRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GiftVoucherRedemptionRequest call({
    Object? giftVoucherId = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
  }) {
    return GiftVoucherRedemptionRequest(
      giftVoucherId:
          giftVoucherId == const $CopyWithPlaceholder() || giftVoucherId == null
          ? _value.giftVoucherId
          // ignore: cast_nullable_to_non_nullable
          : giftVoucherId as String,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
    );
  }
}

extension $GiftVoucherRedemptionRequestCopyWith
    on GiftVoucherRedemptionRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGiftVoucherRedemptionRequest.copyWith(...)` or `instanceOfGiftVoucherRedemptionRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftVoucherRedemptionRequestCWProxy get copyWith =>
      _$GiftVoucherRedemptionRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftVoucherRedemptionRequest _$GiftVoucherRedemptionRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GiftVoucherRedemptionRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['giftVoucherId', 'amount']);
  final val = GiftVoucherRedemptionRequest(
    giftVoucherId: $checkedConvert('giftVoucherId', (v) => v as String),
    amount: $checkedConvert(
      'amount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$GiftVoucherRedemptionRequestToJson(
  GiftVoucherRedemptionRequest instance,
) => <String, dynamic>{
  'giftVoucherId': instance.giftVoucherId,
  'amount': instance.amount.toJson(),
};

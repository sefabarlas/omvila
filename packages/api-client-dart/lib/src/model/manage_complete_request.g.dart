// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_complete_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageCompleteRequestCWProxy {
  ManageCompleteRequest payments(List<CompletionPayment> payments);

  ManageCompleteRequest packageRedemptions(
    List<PackageRedemptionRequest>? packageRedemptions,
  );

  ManageCompleteRequest loyaltyRewardRedemption(
    LoyaltyRewardRedemptionRequest? loyaltyRewardRedemption,
  );

  ManageCompleteRequest giftVoucherRedemptions(
    List<GiftVoucherRedemptionRequest>? giftVoucherRedemptions,
  );

  ManageCompleteRequest productLines(List<ProductLineRequest>? productLines);

  ManageCompleteRequest productSellerStaffId(String? productSellerStaffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCompleteRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCompleteRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageCompleteRequest call({
    List<CompletionPayment> payments,
    List<PackageRedemptionRequest>? packageRedemptions,
    LoyaltyRewardRedemptionRequest? loyaltyRewardRedemption,
    List<GiftVoucherRedemptionRequest>? giftVoucherRedemptions,
    List<ProductLineRequest>? productLines,
    String? productSellerStaffId,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageCompleteRequest.copyWith(...)` or call `instanceOfManageCompleteRequest.copyWith.fieldName(value)` for a single field.
class _$ManageCompleteRequestCWProxyImpl
    implements _$ManageCompleteRequestCWProxy {
  const _$ManageCompleteRequestCWProxyImpl(this._value);

  final ManageCompleteRequest _value;

  @override
  ManageCompleteRequest payments(List<CompletionPayment> payments) =>
      call(payments: payments);

  @override
  ManageCompleteRequest packageRedemptions(
    List<PackageRedemptionRequest>? packageRedemptions,
  ) => call(packageRedemptions: packageRedemptions);

  @override
  ManageCompleteRequest loyaltyRewardRedemption(
    LoyaltyRewardRedemptionRequest? loyaltyRewardRedemption,
  ) => call(loyaltyRewardRedemption: loyaltyRewardRedemption);

  @override
  ManageCompleteRequest giftVoucherRedemptions(
    List<GiftVoucherRedemptionRequest>? giftVoucherRedemptions,
  ) => call(giftVoucherRedemptions: giftVoucherRedemptions);

  @override
  ManageCompleteRequest productLines(List<ProductLineRequest>? productLines) =>
      call(productLines: productLines);

  @override
  ManageCompleteRequest productSellerStaffId(String? productSellerStaffId) =>
      call(productSellerStaffId: productSellerStaffId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageCompleteRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageCompleteRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageCompleteRequest call({
    Object? payments = const $CopyWithPlaceholder(),
    Object? packageRedemptions = const $CopyWithPlaceholder(),
    Object? loyaltyRewardRedemption = const $CopyWithPlaceholder(),
    Object? giftVoucherRedemptions = const $CopyWithPlaceholder(),
    Object? productLines = const $CopyWithPlaceholder(),
    Object? productSellerStaffId = const $CopyWithPlaceholder(),
  }) {
    return ManageCompleteRequest(
      payments: payments == const $CopyWithPlaceholder() || payments == null
          ? _value.payments
          // ignore: cast_nullable_to_non_nullable
          : payments as List<CompletionPayment>,
      packageRedemptions: packageRedemptions == const $CopyWithPlaceholder()
          ? _value.packageRedemptions
          // ignore: cast_nullable_to_non_nullable
          : packageRedemptions as List<PackageRedemptionRequest>?,
      loyaltyRewardRedemption:
          loyaltyRewardRedemption == const $CopyWithPlaceholder()
          ? _value.loyaltyRewardRedemption
          // ignore: cast_nullable_to_non_nullable
          : loyaltyRewardRedemption as LoyaltyRewardRedemptionRequest?,
      giftVoucherRedemptions:
          giftVoucherRedemptions == const $CopyWithPlaceholder()
          ? _value.giftVoucherRedemptions
          // ignore: cast_nullable_to_non_nullable
          : giftVoucherRedemptions as List<GiftVoucherRedemptionRequest>?,
      productLines: productLines == const $CopyWithPlaceholder()
          ? _value.productLines
          // ignore: cast_nullable_to_non_nullable
          : productLines as List<ProductLineRequest>?,
      productSellerStaffId: productSellerStaffId == const $CopyWithPlaceholder()
          ? _value.productSellerStaffId
          // ignore: cast_nullable_to_non_nullable
          : productSellerStaffId as String?,
    );
  }
}

extension $ManageCompleteRequestCopyWith on ManageCompleteRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageCompleteRequest.copyWith(...)` or `instanceOfManageCompleteRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageCompleteRequestCWProxy get copyWith =>
      _$ManageCompleteRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageCompleteRequest _$ManageCompleteRequestFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('ManageCompleteRequest', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['payments']);
  final val = ManageCompleteRequest(
    payments: $checkedConvert(
      'payments',
      (v) => (v as List<dynamic>)
          .map((e) => CompletionPayment.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    packageRedemptions: $checkedConvert(
      'packageRedemptions',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => PackageRedemptionRequest.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    loyaltyRewardRedemption: $checkedConvert(
      'loyaltyRewardRedemption',
      (v) => v == null
          ? null
          : LoyaltyRewardRedemptionRequest.fromJson(v as Map<String, dynamic>),
    ),
    giftVoucherRedemptions: $checkedConvert(
      'giftVoucherRedemptions',
      (v) => (v as List<dynamic>?)
          ?.map(
            (e) => GiftVoucherRedemptionRequest.fromJson(
              e as Map<String, dynamic>,
            ),
          )
          .toList(),
    ),
    productLines: $checkedConvert(
      'productLines',
      (v) => (v as List<dynamic>?)
          ?.map((e) => ProductLineRequest.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    productSellerStaffId: $checkedConvert(
      'productSellerStaffId',
      (v) => v as String?,
    ),
  );
  return val;
});

Map<String, dynamic> _$ManageCompleteRequestToJson(
  ManageCompleteRequest instance,
) => <String, dynamic>{
  'payments': instance.payments.map((e) => e.toJson()).toList(),
  'packageRedemptions': ?instance.packageRedemptions
      ?.map((e) => e.toJson())
      .toList(),
  'loyaltyRewardRedemption': ?instance.loyaltyRewardRedemption?.toJson(),
  'giftVoucherRedemptions': ?instance.giftVoucherRedemptions
      ?.map((e) => e.toJson())
      .toList(),
  'productLines': ?instance.productLines?.map((e) => e.toJson()).toList(),
  'productSellerStaffId': ?instance.productSellerStaffId,
};

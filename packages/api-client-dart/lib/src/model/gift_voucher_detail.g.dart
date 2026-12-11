// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_voucher_detail.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftVoucherDetailCWProxy {
  GiftVoucherDetail id(String id);

  GiftVoucherDetail code(String code);

  GiftVoucherDetail displayCode(String displayCode);

  GiftVoucherDetail branchId(String branchId);

  GiftVoucherDetail branchName(String branchName);

  GiftVoucherDetail amount(Money amount);

  GiftVoucherDetail balance(Money balance);

  GiftVoucherDetail soldUtc(DateTime soldUtc);

  GiftVoucherDetail expiresOn(DateTime expiresOn);

  GiftVoucherDetail purchaser(CustomerRef? purchaser);

  GiftVoucherDetail status(GiftVoucherStatus status);

  GiftVoucherDetail version(String version);

  GiftVoucherDetail paymentMethod(CollectedPaymentMethod paymentMethod);

  GiftVoucherDetail soldByName(String? soldByName);

  GiftVoucherDetail cancelledUtc(DateTime? cancelledUtc);

  GiftVoucherDetail cancelledByName(String? cancelledByName);

  GiftVoucherDetail cancelReason(String? cancelReason);

  GiftVoucherDetail redemptions(List<GiftVoucherRedemptionView> redemptions);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherDetail(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherDetail(...).copyWith(id: 12, name: "My name")
  /// ```
  GiftVoucherDetail call({
    String id,
    String code,
    String displayCode,
    String branchId,
    String branchName,
    Money amount,
    Money balance,
    DateTime soldUtc,
    DateTime expiresOn,
    CustomerRef? purchaser,
    GiftVoucherStatus status,
    String version,
    CollectedPaymentMethod paymentMethod,
    String? soldByName,
    DateTime? cancelledUtc,
    String? cancelledByName,
    String? cancelReason,
    List<GiftVoucherRedemptionView> redemptions,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGiftVoucherDetail.copyWith(...)` or call `instanceOfGiftVoucherDetail.copyWith.fieldName(value)` for a single field.
class _$GiftVoucherDetailCWProxyImpl implements _$GiftVoucherDetailCWProxy {
  const _$GiftVoucherDetailCWProxyImpl(this._value);

  final GiftVoucherDetail _value;

  @override
  GiftVoucherDetail id(String id) => call(id: id);

  @override
  GiftVoucherDetail code(String code) => call(code: code);

  @override
  GiftVoucherDetail displayCode(String displayCode) =>
      call(displayCode: displayCode);

  @override
  GiftVoucherDetail branchId(String branchId) => call(branchId: branchId);

  @override
  GiftVoucherDetail branchName(String branchName) =>
      call(branchName: branchName);

  @override
  GiftVoucherDetail amount(Money amount) => call(amount: amount);

  @override
  GiftVoucherDetail balance(Money balance) => call(balance: balance);

  @override
  GiftVoucherDetail soldUtc(DateTime soldUtc) => call(soldUtc: soldUtc);

  @override
  GiftVoucherDetail expiresOn(DateTime expiresOn) => call(expiresOn: expiresOn);

  @override
  GiftVoucherDetail purchaser(CustomerRef? purchaser) =>
      call(purchaser: purchaser);

  @override
  GiftVoucherDetail status(GiftVoucherStatus status) => call(status: status);

  @override
  GiftVoucherDetail version(String version) => call(version: version);

  @override
  GiftVoucherDetail paymentMethod(CollectedPaymentMethod paymentMethod) =>
      call(paymentMethod: paymentMethod);

  @override
  GiftVoucherDetail soldByName(String? soldByName) =>
      call(soldByName: soldByName);

  @override
  GiftVoucherDetail cancelledUtc(DateTime? cancelledUtc) =>
      call(cancelledUtc: cancelledUtc);

  @override
  GiftVoucherDetail cancelledByName(String? cancelledByName) =>
      call(cancelledByName: cancelledByName);

  @override
  GiftVoucherDetail cancelReason(String? cancelReason) =>
      call(cancelReason: cancelReason);

  @override
  GiftVoucherDetail redemptions(List<GiftVoucherRedemptionView> redemptions) =>
      call(redemptions: redemptions);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherDetail(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherDetail(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GiftVoucherDetail call({
    Object? id = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? displayCode = const $CopyWithPlaceholder(),
    Object? branchId = const $CopyWithPlaceholder(),
    Object? branchName = const $CopyWithPlaceholder(),
    Object? amount = const $CopyWithPlaceholder(),
    Object? balance = const $CopyWithPlaceholder(),
    Object? soldUtc = const $CopyWithPlaceholder(),
    Object? expiresOn = const $CopyWithPlaceholder(),
    Object? purchaser = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
    Object? paymentMethod = const $CopyWithPlaceholder(),
    Object? soldByName = const $CopyWithPlaceholder(),
    Object? cancelledUtc = const $CopyWithPlaceholder(),
    Object? cancelledByName = const $CopyWithPlaceholder(),
    Object? cancelReason = const $CopyWithPlaceholder(),
    Object? redemptions = const $CopyWithPlaceholder(),
  }) {
    return GiftVoucherDetail(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      displayCode:
          displayCode == const $CopyWithPlaceholder() || displayCode == null
          ? _value.displayCode
          // ignore: cast_nullable_to_non_nullable
          : displayCode as String,
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      branchName:
          branchName == const $CopyWithPlaceholder() || branchName == null
          ? _value.branchName
          // ignore: cast_nullable_to_non_nullable
          : branchName as String,
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      balance: balance == const $CopyWithPlaceholder() || balance == null
          ? _value.balance
          // ignore: cast_nullable_to_non_nullable
          : balance as Money,
      soldUtc: soldUtc == const $CopyWithPlaceholder() || soldUtc == null
          ? _value.soldUtc
          // ignore: cast_nullable_to_non_nullable
          : soldUtc as DateTime,
      expiresOn: expiresOn == const $CopyWithPlaceholder() || expiresOn == null
          ? _value.expiresOn
          // ignore: cast_nullable_to_non_nullable
          : expiresOn as DateTime,
      purchaser: purchaser == const $CopyWithPlaceholder()
          ? _value.purchaser
          // ignore: cast_nullable_to_non_nullable
          : purchaser as CustomerRef?,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as GiftVoucherStatus,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
      paymentMethod:
          paymentMethod == const $CopyWithPlaceholder() || paymentMethod == null
          ? _value.paymentMethod
          // ignore: cast_nullable_to_non_nullable
          : paymentMethod as CollectedPaymentMethod,
      soldByName: soldByName == const $CopyWithPlaceholder()
          ? _value.soldByName
          // ignore: cast_nullable_to_non_nullable
          : soldByName as String?,
      cancelledUtc: cancelledUtc == const $CopyWithPlaceholder()
          ? _value.cancelledUtc
          // ignore: cast_nullable_to_non_nullable
          : cancelledUtc as DateTime?,
      cancelledByName: cancelledByName == const $CopyWithPlaceholder()
          ? _value.cancelledByName
          // ignore: cast_nullable_to_non_nullable
          : cancelledByName as String?,
      cancelReason: cancelReason == const $CopyWithPlaceholder()
          ? _value.cancelReason
          // ignore: cast_nullable_to_non_nullable
          : cancelReason as String?,
      redemptions:
          redemptions == const $CopyWithPlaceholder() || redemptions == null
          ? _value.redemptions
          // ignore: cast_nullable_to_non_nullable
          : redemptions as List<GiftVoucherRedemptionView>,
    );
  }
}

extension $GiftVoucherDetailCopyWith on GiftVoucherDetail {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGiftVoucherDetail.copyWith(...)` or `instanceOfGiftVoucherDetail.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftVoucherDetailCWProxy get copyWith =>
      _$GiftVoucherDetailCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftVoucherDetail _$GiftVoucherDetailFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GiftVoucherDetail', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'code',
      'displayCode',
      'branchId',
      'branchName',
      'amount',
      'balance',
      'soldUtc',
      'expiresOn',
      'status',
      'version',
      'paymentMethod',
      'redemptions',
    ],
  );
  final val = GiftVoucherDetail(
    id: $checkedConvert('id', (v) => v as String),
    code: $checkedConvert('code', (v) => v as String),
    displayCode: $checkedConvert('displayCode', (v) => v as String),
    branchId: $checkedConvert('branchId', (v) => v as String),
    branchName: $checkedConvert('branchName', (v) => v as String),
    amount: $checkedConvert(
      'amount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    balance: $checkedConvert(
      'balance',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    soldUtc: $checkedConvert('soldUtc', (v) => DateTime.parse(v as String)),
    expiresOn: $checkedConvert(
      'expiresOn',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    purchaser: $checkedConvert(
      'purchaser',
      (v) => v == null ? null : CustomerRef.fromJson(v as Map<String, dynamic>),
    ),
    status: $checkedConvert(
      'status',
      (v) => $enumDecode(
        _$GiftVoucherStatusEnumMap,
        v,
        unknownValue: GiftVoucherStatus.unknownDefaultOpenApi,
      ),
    ),
    version: $checkedConvert('version', (v) => v as String),
    paymentMethod: $checkedConvert(
      'paymentMethod',
      (v) => $enumDecode(
        _$CollectedPaymentMethodEnumMap,
        v,
        unknownValue: CollectedPaymentMethod.unknownDefaultOpenApi,
      ),
    ),
    soldByName: $checkedConvert('soldByName', (v) => v as String?),
    cancelledUtc: $checkedConvert(
      'cancelledUtc',
      (v) => v == null ? null : DateTime.parse(v as String),
    ),
    cancelledByName: $checkedConvert('cancelledByName', (v) => v as String?),
    cancelReason: $checkedConvert('cancelReason', (v) => v as String?),
    redemptions: $checkedConvert(
      'redemptions',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                GiftVoucherRedemptionView.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$GiftVoucherDetailToJson(GiftVoucherDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'displayCode': instance.displayCode,
      'branchId': instance.branchId,
      'branchName': instance.branchName,
      'amount': instance.amount.toJson(),
      'balance': instance.balance.toJson(),
      'soldUtc': instance.soldUtc.toIso8601String(),
      'expiresOn': const DateOnlyConverter().toJson(instance.expiresOn),
      'purchaser': ?instance.purchaser?.toJson(),
      'status': _$GiftVoucherStatusEnumMap[instance.status]!,
      'version': instance.version,
      'paymentMethod': _$CollectedPaymentMethodEnumMap[instance.paymentMethod]!,
      'soldByName': ?instance.soldByName,
      'cancelledUtc': ?instance.cancelledUtc?.toIso8601String(),
      'cancelledByName': ?instance.cancelledByName,
      'cancelReason': ?instance.cancelReason,
      'redemptions': instance.redemptions.map((e) => e.toJson()).toList(),
    };

const _$GiftVoucherStatusEnumMap = {
  GiftVoucherStatus.active: 'Active',
  GiftVoucherStatus.redeemed: 'Redeemed',
  GiftVoucherStatus.expired: 'Expired',
  GiftVoucherStatus.cancelled: 'Cancelled',
  GiftVoucherStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$CollectedPaymentMethodEnumMap = {
  CollectedPaymentMethod.cash: 'Cash',
  CollectedPaymentMethod.card: 'Card',
  CollectedPaymentMethod.transfer: 'Transfer',
  CollectedPaymentMethod.unknownDefaultOpenApi: 'unknown_default_open_api',
};

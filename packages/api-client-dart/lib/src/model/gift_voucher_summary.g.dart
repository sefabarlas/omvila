// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_voucher_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftVoucherSummaryCWProxy {
  GiftVoucherSummary id(String id);

  GiftVoucherSummary code(String code);

  GiftVoucherSummary displayCode(String displayCode);

  GiftVoucherSummary branchId(String branchId);

  GiftVoucherSummary branchName(String branchName);

  GiftVoucherSummary amount(Money amount);

  GiftVoucherSummary balance(Money balance);

  GiftVoucherSummary soldUtc(DateTime soldUtc);

  GiftVoucherSummary expiresOn(DateTime expiresOn);

  GiftVoucherSummary purchaser(CustomerRef? purchaser);

  GiftVoucherSummary status(GiftVoucherStatus status);

  GiftVoucherSummary version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  GiftVoucherSummary call({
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
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGiftVoucherSummary.copyWith(...)` or call `instanceOfGiftVoucherSummary.copyWith.fieldName(value)` for a single field.
class _$GiftVoucherSummaryCWProxyImpl implements _$GiftVoucherSummaryCWProxy {
  const _$GiftVoucherSummaryCWProxyImpl(this._value);

  final GiftVoucherSummary _value;

  @override
  GiftVoucherSummary id(String id) => call(id: id);

  @override
  GiftVoucherSummary code(String code) => call(code: code);

  @override
  GiftVoucherSummary displayCode(String displayCode) =>
      call(displayCode: displayCode);

  @override
  GiftVoucherSummary branchId(String branchId) => call(branchId: branchId);

  @override
  GiftVoucherSummary branchName(String branchName) =>
      call(branchName: branchName);

  @override
  GiftVoucherSummary amount(Money amount) => call(amount: amount);

  @override
  GiftVoucherSummary balance(Money balance) => call(balance: balance);

  @override
  GiftVoucherSummary soldUtc(DateTime soldUtc) => call(soldUtc: soldUtc);

  @override
  GiftVoucherSummary expiresOn(DateTime expiresOn) =>
      call(expiresOn: expiresOn);

  @override
  GiftVoucherSummary purchaser(CustomerRef? purchaser) =>
      call(purchaser: purchaser);

  @override
  GiftVoucherSummary status(GiftVoucherStatus status) => call(status: status);

  @override
  GiftVoucherSummary version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GiftVoucherSummary call({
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
  }) {
    return GiftVoucherSummary(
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
    );
  }
}

extension $GiftVoucherSummaryCopyWith on GiftVoucherSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGiftVoucherSummary.copyWith(...)` or `instanceOfGiftVoucherSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftVoucherSummaryCWProxy get copyWith =>
      _$GiftVoucherSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftVoucherSummary _$GiftVoucherSummaryFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GiftVoucherSummary', json, ($checkedConvert) {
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
        ],
      );
      final val = GiftVoucherSummary(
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
          (v) => v == null
              ? null
              : CustomerRef.fromJson(v as Map<String, dynamic>),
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
      );
      return val;
    });

Map<String, dynamic> _$GiftVoucherSummaryToJson(GiftVoucherSummary instance) =>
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
    };

const _$GiftVoucherStatusEnumMap = {
  GiftVoucherStatus.active: 'Active',
  GiftVoucherStatus.redeemed: 'Redeemed',
  GiftVoucherStatus.expired: 'Expired',
  GiftVoucherStatus.cancelled: 'Cancelled',
  GiftVoucherStatus.unknownDefaultOpenApi: 'unknown_default_open_api',
};

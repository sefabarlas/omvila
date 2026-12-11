// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gift_voucher_list_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GiftVoucherListSummaryCWProxy {
  GiftVoucherListSummary activeCount(int activeCount);

  GiftVoucherListSummary activeBalance(Money activeBalance);

  GiftVoucherListSummary soldThisMonthCount(int soldThisMonthCount);

  GiftVoucherListSummary soldThisMonthAmount(Money soldThisMonthAmount);

  GiftVoucherListSummary expiringSoonCount(int expiringSoonCount);

  GiftVoucherListSummary redeemedThisMonth(Money redeemedThisMonth);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherListSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherListSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  GiftVoucherListSummary call({
    int activeCount,
    Money activeBalance,
    int soldThisMonthCount,
    Money soldThisMonthAmount,
    int expiringSoonCount,
    Money redeemedThisMonth,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGiftVoucherListSummary.copyWith(...)` or call `instanceOfGiftVoucherListSummary.copyWith.fieldName(value)` for a single field.
class _$GiftVoucherListSummaryCWProxyImpl
    implements _$GiftVoucherListSummaryCWProxy {
  const _$GiftVoucherListSummaryCWProxyImpl(this._value);

  final GiftVoucherListSummary _value;

  @override
  GiftVoucherListSummary activeCount(int activeCount) =>
      call(activeCount: activeCount);

  @override
  GiftVoucherListSummary activeBalance(Money activeBalance) =>
      call(activeBalance: activeBalance);

  @override
  GiftVoucherListSummary soldThisMonthCount(int soldThisMonthCount) =>
      call(soldThisMonthCount: soldThisMonthCount);

  @override
  GiftVoucherListSummary soldThisMonthAmount(Money soldThisMonthAmount) =>
      call(soldThisMonthAmount: soldThisMonthAmount);

  @override
  GiftVoucherListSummary expiringSoonCount(int expiringSoonCount) =>
      call(expiringSoonCount: expiringSoonCount);

  @override
  GiftVoucherListSummary redeemedThisMonth(Money redeemedThisMonth) =>
      call(redeemedThisMonth: redeemedThisMonth);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GiftVoucherListSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GiftVoucherListSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GiftVoucherListSummary call({
    Object? activeCount = const $CopyWithPlaceholder(),
    Object? activeBalance = const $CopyWithPlaceholder(),
    Object? soldThisMonthCount = const $CopyWithPlaceholder(),
    Object? soldThisMonthAmount = const $CopyWithPlaceholder(),
    Object? expiringSoonCount = const $CopyWithPlaceholder(),
    Object? redeemedThisMonth = const $CopyWithPlaceholder(),
  }) {
    return GiftVoucherListSummary(
      activeCount:
          activeCount == const $CopyWithPlaceholder() || activeCount == null
          ? _value.activeCount
          // ignore: cast_nullable_to_non_nullable
          : activeCount as int,
      activeBalance:
          activeBalance == const $CopyWithPlaceholder() || activeBalance == null
          ? _value.activeBalance
          // ignore: cast_nullable_to_non_nullable
          : activeBalance as Money,
      soldThisMonthCount:
          soldThisMonthCount == const $CopyWithPlaceholder() ||
              soldThisMonthCount == null
          ? _value.soldThisMonthCount
          // ignore: cast_nullable_to_non_nullable
          : soldThisMonthCount as int,
      soldThisMonthAmount:
          soldThisMonthAmount == const $CopyWithPlaceholder() ||
              soldThisMonthAmount == null
          ? _value.soldThisMonthAmount
          // ignore: cast_nullable_to_non_nullable
          : soldThisMonthAmount as Money,
      expiringSoonCount:
          expiringSoonCount == const $CopyWithPlaceholder() ||
              expiringSoonCount == null
          ? _value.expiringSoonCount
          // ignore: cast_nullable_to_non_nullable
          : expiringSoonCount as int,
      redeemedThisMonth:
          redeemedThisMonth == const $CopyWithPlaceholder() ||
              redeemedThisMonth == null
          ? _value.redeemedThisMonth
          // ignore: cast_nullable_to_non_nullable
          : redeemedThisMonth as Money,
    );
  }
}

extension $GiftVoucherListSummaryCopyWith on GiftVoucherListSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGiftVoucherListSummary.copyWith(...)` or `instanceOfGiftVoucherListSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GiftVoucherListSummaryCWProxy get copyWith =>
      _$GiftVoucherListSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GiftVoucherListSummary _$GiftVoucherListSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('GiftVoucherListSummary', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'activeCount',
      'activeBalance',
      'soldThisMonthCount',
      'soldThisMonthAmount',
      'expiringSoonCount',
      'redeemedThisMonth',
    ],
  );
  final val = GiftVoucherListSummary(
    activeCount: $checkedConvert('activeCount', (v) => (v as num).toInt()),
    activeBalance: $checkedConvert(
      'activeBalance',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    soldThisMonthCount: $checkedConvert(
      'soldThisMonthCount',
      (v) => (v as num).toInt(),
    ),
    soldThisMonthAmount: $checkedConvert(
      'soldThisMonthAmount',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    expiringSoonCount: $checkedConvert(
      'expiringSoonCount',
      (v) => (v as num).toInt(),
    ),
    redeemedThisMonth: $checkedConvert(
      'redeemedThisMonth',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
  );
  return val;
});

Map<String, dynamic> _$GiftVoucherListSummaryToJson(
  GiftVoucherListSummary instance,
) => <String, dynamic>{
  'activeCount': instance.activeCount,
  'activeBalance': instance.activeBalance.toJson(),
  'soldThisMonthCount': instance.soldThisMonthCount,
  'soldThisMonthAmount': instance.soldThisMonthAmount.toJson(),
  'expiringSoonCount': instance.expiringSoonCount,
  'redeemedThisMonth': instance.redeemedThisMonth.toJson(),
};

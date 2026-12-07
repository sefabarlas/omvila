// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_day.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CashDayCWProxy {
  CashDay branchId(String branchId);

  CashDay date(DateTime date);

  CashDay timeZone(String timeZone);

  CashDay status(CashDayStatusEnum status);

  CashDay total(CashMethodTotal total);

  CashDay cash(CashMethodTotal cash);

  CashDay card(CashMethodTotal card);

  CashDay transfer(CashDayTransfer transfer);

  CashDay cashRefunded(Money? cashRefunded);

  CashDay expectedCash(Money expectedCash);

  CashDay payments(List<PaymentView> payments);

  CashDay closing(CashDayClosing? closing);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashDay(...).copyWith(id: 12, name: "My name")
  /// ```
  CashDay call({
    String branchId,
    DateTime date,
    String timeZone,
    CashDayStatusEnum status,
    CashMethodTotal total,
    CashMethodTotal cash,
    CashMethodTotal card,
    CashDayTransfer transfer,
    Money? cashRefunded,
    Money expectedCash,
    List<PaymentView> payments,
    CashDayClosing? closing,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCashDay.copyWith(...)` or call `instanceOfCashDay.copyWith.fieldName(value)` for a single field.
class _$CashDayCWProxyImpl implements _$CashDayCWProxy {
  const _$CashDayCWProxyImpl(this._value);

  final CashDay _value;

  @override
  CashDay branchId(String branchId) => call(branchId: branchId);

  @override
  CashDay date(DateTime date) => call(date: date);

  @override
  CashDay timeZone(String timeZone) => call(timeZone: timeZone);

  @override
  CashDay status(CashDayStatusEnum status) => call(status: status);

  @override
  CashDay total(CashMethodTotal total) => call(total: total);

  @override
  CashDay cash(CashMethodTotal cash) => call(cash: cash);

  @override
  CashDay card(CashMethodTotal card) => call(card: card);

  @override
  CashDay transfer(CashDayTransfer transfer) => call(transfer: transfer);

  @override
  CashDay cashRefunded(Money? cashRefunded) => call(cashRefunded: cashRefunded);

  @override
  CashDay expectedCash(Money expectedCash) => call(expectedCash: expectedCash);

  @override
  CashDay payments(List<PaymentView> payments) => call(payments: payments);

  @override
  CashDay closing(CashDayClosing? closing) => call(closing: closing);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashDay(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashDay(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CashDay call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? total = const $CopyWithPlaceholder(),
    Object? cash = const $CopyWithPlaceholder(),
    Object? card = const $CopyWithPlaceholder(),
    Object? transfer = const $CopyWithPlaceholder(),
    Object? cashRefunded = const $CopyWithPlaceholder(),
    Object? expectedCash = const $CopyWithPlaceholder(),
    Object? payments = const $CopyWithPlaceholder(),
    Object? closing = const $CopyWithPlaceholder(),
  }) {
    return CashDay(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      timeZone: timeZone == const $CopyWithPlaceholder() || timeZone == null
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as CashDayStatusEnum,
      total: total == const $CopyWithPlaceholder() || total == null
          ? _value.total
          // ignore: cast_nullable_to_non_nullable
          : total as CashMethodTotal,
      cash: cash == const $CopyWithPlaceholder() || cash == null
          ? _value.cash
          // ignore: cast_nullable_to_non_nullable
          : cash as CashMethodTotal,
      card: card == const $CopyWithPlaceholder() || card == null
          ? _value.card
          // ignore: cast_nullable_to_non_nullable
          : card as CashMethodTotal,
      transfer: transfer == const $CopyWithPlaceholder() || transfer == null
          ? _value.transfer
          // ignore: cast_nullable_to_non_nullable
          : transfer as CashDayTransfer,
      cashRefunded: cashRefunded == const $CopyWithPlaceholder()
          ? _value.cashRefunded
          // ignore: cast_nullable_to_non_nullable
          : cashRefunded as Money?,
      expectedCash:
          expectedCash == const $CopyWithPlaceholder() || expectedCash == null
          ? _value.expectedCash
          // ignore: cast_nullable_to_non_nullable
          : expectedCash as Money,
      payments: payments == const $CopyWithPlaceholder() || payments == null
          ? _value.payments
          // ignore: cast_nullable_to_non_nullable
          : payments as List<PaymentView>,
      closing: closing == const $CopyWithPlaceholder()
          ? _value.closing
          // ignore: cast_nullable_to_non_nullable
          : closing as CashDayClosing?,
    );
  }
}

extension $CashDayCopyWith on CashDay {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCashDay.copyWith(...)` or `instanceOfCashDay.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CashDayCWProxy get copyWith => _$CashDayCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashDay _$CashDayFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashDay', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'branchId',
          'date',
          'timeZone',
          'status',
          'total',
          'cash',
          'card',
          'transfer',
          'expectedCash',
          'payments',
          'closing',
        ],
      );
      final val = CashDay(
        branchId: $checkedConvert('branchId', (v) => v as String),
        date: $checkedConvert(
          'date',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        timeZone: $checkedConvert('timeZone', (v) => v as String),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$CashDayStatusEnumEnumMap,
            v,
            unknownValue: CashDayStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        total: $checkedConvert(
          'total',
          (v) => CashMethodTotal.fromJson(v as Map<String, dynamic>),
        ),
        cash: $checkedConvert(
          'cash',
          (v) => CashMethodTotal.fromJson(v as Map<String, dynamic>),
        ),
        card: $checkedConvert(
          'card',
          (v) => CashMethodTotal.fromJson(v as Map<String, dynamic>),
        ),
        transfer: $checkedConvert(
          'transfer',
          (v) => CashDayTransfer.fromJson(v as Map<String, dynamic>),
        ),
        cashRefunded: $checkedConvert(
          'cashRefunded',
          (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
        ),
        expectedCash: $checkedConvert(
          'expectedCash',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        payments: $checkedConvert(
          'payments',
          (v) => (v as List<dynamic>)
              .map((e) => PaymentView.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        closing: $checkedConvert(
          'closing',
          (v) => v == null
              ? null
              : CashDayClosing.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CashDayToJson(CashDay instance) => <String, dynamic>{
  'branchId': instance.branchId,
  'date': const DateOnlyConverter().toJson(instance.date),
  'timeZone': instance.timeZone,
  'status': _$CashDayStatusEnumEnumMap[instance.status]!,
  'total': instance.total.toJson(),
  'cash': instance.cash.toJson(),
  'card': instance.card.toJson(),
  'transfer': instance.transfer.toJson(),
  'cashRefunded': ?instance.cashRefunded?.toJson(),
  'expectedCash': instance.expectedCash.toJson(),
  'payments': instance.payments.map((e) => e.toJson()).toList(),
  'closing': instance.closing?.toJson(),
};

const _$CashDayStatusEnumEnumMap = {
  CashDayStatusEnum.open: 'Open',
  CashDayStatusEnum.closed: 'Closed',
  CashDayStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_day_transfer.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CashDayTransferCWProxy {
  CashDayTransfer amount(Money amount);

  CashDayTransfer count(int count);

  CashDayTransfer depositAmount(Money depositAmount);

  CashDayTransfer otherAmount(Money otherAmount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashDayTransfer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashDayTransfer(...).copyWith(id: 12, name: "My name")
  /// ```
  CashDayTransfer call({
    Money amount,
    int count,
    Money depositAmount,
    Money otherAmount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCashDayTransfer.copyWith(...)` or call `instanceOfCashDayTransfer.copyWith.fieldName(value)` for a single field.
class _$CashDayTransferCWProxyImpl implements _$CashDayTransferCWProxy {
  const _$CashDayTransferCWProxyImpl(this._value);

  final CashDayTransfer _value;

  @override
  CashDayTransfer amount(Money amount) => call(amount: amount);

  @override
  CashDayTransfer count(int count) => call(count: count);

  @override
  CashDayTransfer depositAmount(Money depositAmount) =>
      call(depositAmount: depositAmount);

  @override
  CashDayTransfer otherAmount(Money otherAmount) =>
      call(otherAmount: otherAmount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashDayTransfer(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashDayTransfer(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CashDayTransfer call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? count = const $CopyWithPlaceholder(),
    Object? depositAmount = const $CopyWithPlaceholder(),
    Object? otherAmount = const $CopyWithPlaceholder(),
  }) {
    return CashDayTransfer(
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
      depositAmount:
          depositAmount == const $CopyWithPlaceholder() || depositAmount == null
          ? _value.depositAmount
          // ignore: cast_nullable_to_non_nullable
          : depositAmount as Money,
      otherAmount:
          otherAmount == const $CopyWithPlaceholder() || otherAmount == null
          ? _value.otherAmount
          // ignore: cast_nullable_to_non_nullable
          : otherAmount as Money,
    );
  }
}

extension $CashDayTransferCopyWith on CashDayTransfer {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCashDayTransfer.copyWith(...)` or `instanceOfCashDayTransfer.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CashDayTransferCWProxy get copyWith => _$CashDayTransferCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashDayTransfer _$CashDayTransferFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashDayTransfer', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['amount', 'count', 'depositAmount', 'otherAmount'],
      );
      final val = CashDayTransfer(
        amount: $checkedConvert(
          'amount',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        count: $checkedConvert('count', (v) => (v as num).toInt()),
        depositAmount: $checkedConvert(
          'depositAmount',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        otherAmount: $checkedConvert(
          'otherAmount',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CashDayTransferToJson(CashDayTransfer instance) =>
    <String, dynamic>{
      'amount': instance.amount.toJson(),
      'count': instance.count,
      'depositAmount': instance.depositAmount.toJson(),
      'otherAmount': instance.otherAmount.toJson(),
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cash_method_total.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CashMethodTotalCWProxy {
  CashMethodTotal amount(Money amount);

  CashMethodTotal count(int count);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashMethodTotal(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashMethodTotal(...).copyWith(id: 12, name: "My name")
  /// ```
  CashMethodTotal call({Money amount, int count});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCashMethodTotal.copyWith(...)` or call `instanceOfCashMethodTotal.copyWith.fieldName(value)` for a single field.
class _$CashMethodTotalCWProxyImpl implements _$CashMethodTotalCWProxy {
  const _$CashMethodTotalCWProxyImpl(this._value);

  final CashMethodTotal _value;

  @override
  CashMethodTotal amount(Money amount) => call(amount: amount);

  @override
  CashMethodTotal count(int count) => call(count: count);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CashMethodTotal(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CashMethodTotal(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CashMethodTotal call({
    Object? amount = const $CopyWithPlaceholder(),
    Object? count = const $CopyWithPlaceholder(),
  }) {
    return CashMethodTotal(
      amount: amount == const $CopyWithPlaceholder() || amount == null
          ? _value.amount
          // ignore: cast_nullable_to_non_nullable
          : amount as Money,
      count: count == const $CopyWithPlaceholder() || count == null
          ? _value.count
          // ignore: cast_nullable_to_non_nullable
          : count as int,
    );
  }
}

extension $CashMethodTotalCopyWith on CashMethodTotal {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCashMethodTotal.copyWith(...)` or `instanceOfCashMethodTotal.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CashMethodTotalCWProxy get copyWith => _$CashMethodTotalCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CashMethodTotal _$CashMethodTotalFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CashMethodTotal', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['amount', 'count']);
      final val = CashMethodTotal(
        amount: $checkedConvert(
          'amount',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        count: $checkedConvert('count', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CashMethodTotalToJson(CashMethodTotal instance) =>
    <String, dynamic>{
      'amount': instance.amount.toJson(),
      'count': instance.count,
    };

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'commission_day_amount.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CommissionDayAmountCWProxy {
  CommissionDayAmount date(DateTime date);

  CommissionDayAmount amountMinor(int amountMinor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CommissionDayAmount(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CommissionDayAmount(...).copyWith(id: 12, name: "My name")
  /// ```
  CommissionDayAmount call({DateTime date, int amountMinor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCommissionDayAmount.copyWith(...)` or call `instanceOfCommissionDayAmount.copyWith.fieldName(value)` for a single field.
class _$CommissionDayAmountCWProxyImpl implements _$CommissionDayAmountCWProxy {
  const _$CommissionDayAmountCWProxyImpl(this._value);

  final CommissionDayAmount _value;

  @override
  CommissionDayAmount date(DateTime date) => call(date: date);

  @override
  CommissionDayAmount amountMinor(int amountMinor) =>
      call(amountMinor: amountMinor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CommissionDayAmount(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CommissionDayAmount(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CommissionDayAmount call({
    Object? date = const $CopyWithPlaceholder(),
    Object? amountMinor = const $CopyWithPlaceholder(),
  }) {
    return CommissionDayAmount(
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      amountMinor:
          amountMinor == const $CopyWithPlaceholder() || amountMinor == null
          ? _value.amountMinor
          // ignore: cast_nullable_to_non_nullable
          : amountMinor as int,
    );
  }
}

extension $CommissionDayAmountCopyWith on CommissionDayAmount {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCommissionDayAmount.copyWith(...)` or `instanceOfCommissionDayAmount.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CommissionDayAmountCWProxy get copyWith =>
      _$CommissionDayAmountCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CommissionDayAmount _$CommissionDayAmountFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CommissionDayAmount', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['date', 'amountMinor']);
      final val = CommissionDayAmount(
        date: $checkedConvert(
          'date',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        amountMinor: $checkedConvert('amountMinor', (v) => (v as num).toInt()),
      );
      return val;
    });

Map<String, dynamic> _$CommissionDayAmountToJson(
  CommissionDayAmount instance,
) => <String, dynamic>{
  'date': const DateOnlyConverter().toJson(instance.date),
  'amountMinor': instance.amountMinor,
};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_commission.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$TodayCommissionCWProxy {
  TodayCommission month(String month);

  TodayCommission totalMinor(int totalMinor);

  TodayCommission currency(TodayCommissionCurrencyEnum currency);

  TodayCommission daily(List<CommissionDayAmount> daily);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TodayCommission(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TodayCommission(...).copyWith(id: 12, name: "My name")
  /// ```
  TodayCommission call({
    String month,
    int totalMinor,
    TodayCommissionCurrencyEnum currency,
    List<CommissionDayAmount> daily,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfTodayCommission.copyWith(...)` or call `instanceOfTodayCommission.copyWith.fieldName(value)` for a single field.
class _$TodayCommissionCWProxyImpl implements _$TodayCommissionCWProxy {
  const _$TodayCommissionCWProxyImpl(this._value);

  final TodayCommission _value;

  @override
  TodayCommission month(String month) => call(month: month);

  @override
  TodayCommission totalMinor(int totalMinor) => call(totalMinor: totalMinor);

  @override
  TodayCommission currency(TodayCommissionCurrencyEnum currency) =>
      call(currency: currency);

  @override
  TodayCommission daily(List<CommissionDayAmount> daily) => call(daily: daily);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `TodayCommission(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// TodayCommission(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  TodayCommission call({
    Object? month = const $CopyWithPlaceholder(),
    Object? totalMinor = const $CopyWithPlaceholder(),
    Object? currency = const $CopyWithPlaceholder(),
    Object? daily = const $CopyWithPlaceholder(),
  }) {
    return TodayCommission(
      month: month == const $CopyWithPlaceholder() || month == null
          ? _value.month
          // ignore: cast_nullable_to_non_nullable
          : month as String,
      totalMinor:
          totalMinor == const $CopyWithPlaceholder() || totalMinor == null
          ? _value.totalMinor
          // ignore: cast_nullable_to_non_nullable
          : totalMinor as int,
      currency: currency == const $CopyWithPlaceholder() || currency == null
          ? _value.currency
          // ignore: cast_nullable_to_non_nullable
          : currency as TodayCommissionCurrencyEnum,
      daily: daily == const $CopyWithPlaceholder() || daily == null
          ? _value.daily
          // ignore: cast_nullable_to_non_nullable
          : daily as List<CommissionDayAmount>,
    );
  }
}

extension $TodayCommissionCopyWith on TodayCommission {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfTodayCommission.copyWith(...)` or `instanceOfTodayCommission.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$TodayCommissionCWProxy get copyWith => _$TodayCommissionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TodayCommission _$TodayCommissionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('TodayCommission', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['month', 'totalMinor', 'currency', 'daily'],
      );
      final val = TodayCommission(
        month: $checkedConvert('month', (v) => v as String),
        totalMinor: $checkedConvert('totalMinor', (v) => (v as num).toInt()),
        currency: $checkedConvert(
          'currency',
          (v) => $enumDecode(
            _$TodayCommissionCurrencyEnumEnumMap,
            v,
            unknownValue: TodayCommissionCurrencyEnum.unknownDefaultOpenApi,
          ),
        ),
        daily: $checkedConvert(
          'daily',
          (v) => (v as List<dynamic>)
              .map(
                (e) => CommissionDayAmount.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$TodayCommissionToJson(TodayCommission instance) =>
    <String, dynamic>{
      'month': instance.month,
      'totalMinor': instance.totalMinor,
      'currency': _$TodayCommissionCurrencyEnumEnumMap[instance.currency]!,
      'daily': instance.daily.map((e) => e.toJson()).toList(),
    };

const _$TodayCommissionCurrencyEnumEnumMap = {
  TodayCommissionCurrencyEnum.TRY: 'TRY',
  TodayCommissionCurrencyEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

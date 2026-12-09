// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loyalty_reward_summary.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$LoyaltyRewardSummaryCWProxy {
  LoyaltyRewardSummary serviceName(String serviceName);

  LoyaltyRewardSummary expiresOn(DateTime? expiresOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyRewardSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyRewardSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  LoyaltyRewardSummary call({String serviceName, DateTime? expiresOn});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfLoyaltyRewardSummary.copyWith(...)` or call `instanceOfLoyaltyRewardSummary.copyWith.fieldName(value)` for a single field.
class _$LoyaltyRewardSummaryCWProxyImpl
    implements _$LoyaltyRewardSummaryCWProxy {
  const _$LoyaltyRewardSummaryCWProxyImpl(this._value);

  final LoyaltyRewardSummary _value;

  @override
  LoyaltyRewardSummary serviceName(String serviceName) =>
      call(serviceName: serviceName);

  @override
  LoyaltyRewardSummary expiresOn(DateTime? expiresOn) =>
      call(expiresOn: expiresOn);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `LoyaltyRewardSummary(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// LoyaltyRewardSummary(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  LoyaltyRewardSummary call({
    Object? serviceName = const $CopyWithPlaceholder(),
    Object? expiresOn = const $CopyWithPlaceholder(),
  }) {
    return LoyaltyRewardSummary(
      serviceName:
          serviceName == const $CopyWithPlaceholder() || serviceName == null
          ? _value.serviceName
          // ignore: cast_nullable_to_non_nullable
          : serviceName as String,
      expiresOn: expiresOn == const $CopyWithPlaceholder()
          ? _value.expiresOn
          // ignore: cast_nullable_to_non_nullable
          : expiresOn as DateTime?,
    );
  }
}

extension $LoyaltyRewardSummaryCopyWith on LoyaltyRewardSummary {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfLoyaltyRewardSummary.copyWith(...)` or `instanceOfLoyaltyRewardSummary.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$LoyaltyRewardSummaryCWProxy get copyWith =>
      _$LoyaltyRewardSummaryCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

LoyaltyRewardSummary _$LoyaltyRewardSummaryFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('LoyaltyRewardSummary', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['serviceName', 'expiresOn']);
  final val = LoyaltyRewardSummary(
    serviceName: $checkedConvert('serviceName', (v) => v as String),
    expiresOn: $checkedConvert(
      'expiresOn',
      (v) => _$JsonConverterFromJson<String, DateTime>(
        v,
        const DateOnlyConverter().fromJson,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$LoyaltyRewardSummaryToJson(
  LoyaltyRewardSummary instance,
) => <String, dynamic>{
  'serviceName': instance.serviceName,
  'expiresOn': _$JsonConverterToJson<String, DateTime>(
    instance.expiresOn,
    const DateOnlyConverter().toJson,
  ),
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);

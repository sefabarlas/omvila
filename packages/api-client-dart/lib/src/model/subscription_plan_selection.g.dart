// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_plan_selection.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$SubscriptionPlanSelectionCWProxy {
  SubscriptionPlanSelection planCode(String planCode);

  SubscriptionPlanSelection billingCycle(BillingCycle billingCycle);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionPlanSelection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionPlanSelection(...).copyWith(id: 12, name: "My name")
  /// ```
  SubscriptionPlanSelection call({String planCode, BillingCycle billingCycle});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfSubscriptionPlanSelection.copyWith(...)` or call `instanceOfSubscriptionPlanSelection.copyWith.fieldName(value)` for a single field.
class _$SubscriptionPlanSelectionCWProxyImpl
    implements _$SubscriptionPlanSelectionCWProxy {
  const _$SubscriptionPlanSelectionCWProxyImpl(this._value);

  final SubscriptionPlanSelection _value;

  @override
  SubscriptionPlanSelection planCode(String planCode) =>
      call(planCode: planCode);

  @override
  SubscriptionPlanSelection billingCycle(BillingCycle billingCycle) =>
      call(billingCycle: billingCycle);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `SubscriptionPlanSelection(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// SubscriptionPlanSelection(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  SubscriptionPlanSelection call({
    Object? planCode = const $CopyWithPlaceholder(),
    Object? billingCycle = const $CopyWithPlaceholder(),
  }) {
    return SubscriptionPlanSelection(
      planCode: planCode == const $CopyWithPlaceholder() || planCode == null
          ? _value.planCode
          // ignore: cast_nullable_to_non_nullable
          : planCode as String,
      billingCycle:
          billingCycle == const $CopyWithPlaceholder() || billingCycle == null
          ? _value.billingCycle
          // ignore: cast_nullable_to_non_nullable
          : billingCycle as BillingCycle,
    );
  }
}

extension $SubscriptionPlanSelectionCopyWith on SubscriptionPlanSelection {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfSubscriptionPlanSelection.copyWith(...)` or `instanceOfSubscriptionPlanSelection.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$SubscriptionPlanSelectionCWProxy get copyWith =>
      _$SubscriptionPlanSelectionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubscriptionPlanSelection _$SubscriptionPlanSelectionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('SubscriptionPlanSelection', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['planCode', 'billingCycle']);
  final val = SubscriptionPlanSelection(
    planCode: $checkedConvert('planCode', (v) => v as String),
    billingCycle: $checkedConvert(
      'billingCycle',
      (v) => $enumDecode(
        _$BillingCycleEnumMap,
        v,
        unknownValue: BillingCycle.unknownDefaultOpenApi,
      ),
    ),
  );
  return val;
});

Map<String, dynamic> _$SubscriptionPlanSelectionToJson(
  SubscriptionPlanSelection instance,
) => <String, dynamic>{
  'planCode': instance.planCode,
  'billingCycle': _$BillingCycleEnumMap[instance.billingCycle]!,
};

const _$BillingCycleEnumMap = {
  BillingCycle.monthly: 'Monthly',
  BillingCycle.yearly: 'Yearly',
  BillingCycle.unknownDefaultOpenApi: 'unknown_default_open_api',
};

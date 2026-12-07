// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_plan_change.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPlanChangeCWProxy {
  AdminPlanChange planCode(String planCode);

  AdminPlanChange billingCycle(BillingCycle? billingCycle);

  AdminPlanChange reason(String reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPlanChange(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPlanChange(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPlanChange call({
    String planCode,
    BillingCycle? billingCycle,
    String reason,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPlanChange.copyWith(...)` or call `instanceOfAdminPlanChange.copyWith.fieldName(value)` for a single field.
class _$AdminPlanChangeCWProxyImpl implements _$AdminPlanChangeCWProxy {
  const _$AdminPlanChangeCWProxyImpl(this._value);

  final AdminPlanChange _value;

  @override
  AdminPlanChange planCode(String planCode) => call(planCode: planCode);

  @override
  AdminPlanChange billingCycle(BillingCycle? billingCycle) =>
      call(billingCycle: billingCycle);

  @override
  AdminPlanChange reason(String reason) => call(reason: reason);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPlanChange(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPlanChange(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPlanChange call({
    Object? planCode = const $CopyWithPlaceholder(),
    Object? billingCycle = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
  }) {
    return AdminPlanChange(
      planCode: planCode == const $CopyWithPlaceholder() || planCode == null
          ? _value.planCode
          // ignore: cast_nullable_to_non_nullable
          : planCode as String,
      billingCycle: billingCycle == const $CopyWithPlaceholder()
          ? _value.billingCycle
          // ignore: cast_nullable_to_non_nullable
          : billingCycle as BillingCycle?,
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String,
    );
  }
}

extension $AdminPlanChangeCopyWith on AdminPlanChange {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPlanChange.copyWith(...)` or `instanceOfAdminPlanChange.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPlanChangeCWProxy get copyWith => _$AdminPlanChangeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPlanChange _$AdminPlanChangeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminPlanChange', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['planCode', 'reason']);
      final val = AdminPlanChange(
        planCode: $checkedConvert('planCode', (v) => v as String),
        billingCycle: $checkedConvert(
          'billingCycle',
          (v) => $enumDecodeNullable(
            _$BillingCycleEnumMap,
            v,
            unknownValue: BillingCycle.unknownDefaultOpenApi,
          ),
        ),
        reason: $checkedConvert('reason', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminPlanChangeToJson(AdminPlanChange instance) =>
    <String, dynamic>{
      'planCode': instance.planCode,
      'billingCycle': ?_$BillingCycleEnumMap[instance.billingCycle],
      'reason': instance.reason,
    };

const _$BillingCycleEnumMap = {
  BillingCycle.monthly: 'Monthly',
  BillingCycle.yearly: 'Yearly',
  BillingCycle.unknownDefaultOpenApi: 'unknown_default_open_api',
};

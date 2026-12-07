// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_plan_catalog_rules.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPlanCatalogRulesCWProxy {
  AdminPlanCatalogRules trialDays(int trialDays);

  AdminPlanCatalogRules pastDueGraceDays(int pastDueGraceDays);

  AdminPlanCatalogRules trialCredits(int? trialCredits);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPlanCatalogRules(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPlanCatalogRules(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPlanCatalogRules call({
    int trialDays,
    int pastDueGraceDays,
    int? trialCredits,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPlanCatalogRules.copyWith(...)` or call `instanceOfAdminPlanCatalogRules.copyWith.fieldName(value)` for a single field.
class _$AdminPlanCatalogRulesCWProxyImpl
    implements _$AdminPlanCatalogRulesCWProxy {
  const _$AdminPlanCatalogRulesCWProxyImpl(this._value);

  final AdminPlanCatalogRules _value;

  @override
  AdminPlanCatalogRules trialDays(int trialDays) => call(trialDays: trialDays);

  @override
  AdminPlanCatalogRules pastDueGraceDays(int pastDueGraceDays) =>
      call(pastDueGraceDays: pastDueGraceDays);

  @override
  AdminPlanCatalogRules trialCredits(int? trialCredits) =>
      call(trialCredits: trialCredits);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPlanCatalogRules(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPlanCatalogRules(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPlanCatalogRules call({
    Object? trialDays = const $CopyWithPlaceholder(),
    Object? pastDueGraceDays = const $CopyWithPlaceholder(),
    Object? trialCredits = const $CopyWithPlaceholder(),
  }) {
    return AdminPlanCatalogRules(
      trialDays: trialDays == const $CopyWithPlaceholder() || trialDays == null
          ? _value.trialDays
          // ignore: cast_nullable_to_non_nullable
          : trialDays as int,
      pastDueGraceDays:
          pastDueGraceDays == const $CopyWithPlaceholder() ||
              pastDueGraceDays == null
          ? _value.pastDueGraceDays
          // ignore: cast_nullable_to_non_nullable
          : pastDueGraceDays as int,
      trialCredits: trialCredits == const $CopyWithPlaceholder()
          ? _value.trialCredits
          // ignore: cast_nullable_to_non_nullable
          : trialCredits as int?,
    );
  }
}

extension $AdminPlanCatalogRulesCopyWith on AdminPlanCatalogRules {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPlanCatalogRules.copyWith(...)` or `instanceOfAdminPlanCatalogRules.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPlanCatalogRulesCWProxy get copyWith =>
      _$AdminPlanCatalogRulesCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPlanCatalogRules _$AdminPlanCatalogRulesFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminPlanCatalogRules', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['trialDays', 'pastDueGraceDays', 'trialCredits'],
  );
  final val = AdminPlanCatalogRules(
    trialDays: $checkedConvert('trialDays', (v) => (v as num).toInt()),
    pastDueGraceDays: $checkedConvert(
      'pastDueGraceDays',
      (v) => (v as num).toInt(),
    ),
    trialCredits: $checkedConvert('trialCredits', (v) => (v as num?)?.toInt()),
  );
  return val;
});

Map<String, dynamic> _$AdminPlanCatalogRulesToJson(
  AdminPlanCatalogRules instance,
) => <String, dynamic>{
  'trialDays': instance.trialDays,
  'pastDueGraceDays': instance.pastDueGraceDays,
  'trialCredits': instance.trialCredits,
};

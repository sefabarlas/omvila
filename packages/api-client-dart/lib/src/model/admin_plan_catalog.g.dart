// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_plan_catalog.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPlanCatalogCWProxy {
  AdminPlanCatalog plans(List<AdminPlan> plans);

  AdminPlanCatalog rules(AdminPlanCatalogRules rules);

  AdminPlanCatalog version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPlanCatalog(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPlanCatalog(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPlanCatalog call({
    List<AdminPlan> plans,
    AdminPlanCatalogRules rules,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPlanCatalog.copyWith(...)` or call `instanceOfAdminPlanCatalog.copyWith.fieldName(value)` for a single field.
class _$AdminPlanCatalogCWProxyImpl implements _$AdminPlanCatalogCWProxy {
  const _$AdminPlanCatalogCWProxyImpl(this._value);

  final AdminPlanCatalog _value;

  @override
  AdminPlanCatalog plans(List<AdminPlan> plans) => call(plans: plans);

  @override
  AdminPlanCatalog rules(AdminPlanCatalogRules rules) => call(rules: rules);

  @override
  AdminPlanCatalog version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPlanCatalog(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPlanCatalog(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPlanCatalog call({
    Object? plans = const $CopyWithPlaceholder(),
    Object? rules = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return AdminPlanCatalog(
      plans: plans == const $CopyWithPlaceholder() || plans == null
          ? _value.plans
          // ignore: cast_nullable_to_non_nullable
          : plans as List<AdminPlan>,
      rules: rules == const $CopyWithPlaceholder() || rules == null
          ? _value.rules
          // ignore: cast_nullable_to_non_nullable
          : rules as AdminPlanCatalogRules,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $AdminPlanCatalogCopyWith on AdminPlanCatalog {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPlanCatalog.copyWith(...)` or `instanceOfAdminPlanCatalog.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPlanCatalogCWProxy get copyWith => _$AdminPlanCatalogCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPlanCatalog _$AdminPlanCatalogFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminPlanCatalog', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['plans', 'rules', 'version']);
      final val = AdminPlanCatalog(
        plans: $checkedConvert(
          'plans',
          (v) => (v as List<dynamic>)
              .map((e) => AdminPlan.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        rules: $checkedConvert(
          'rules',
          (v) => AdminPlanCatalogRules.fromJson(v as Map<String, dynamic>),
        ),
        version: $checkedConvert('version', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminPlanCatalogToJson(AdminPlanCatalog instance) =>
    <String, dynamic>{
      'plans': instance.plans.map((e) => e.toJson()).toList(),
      'rules': instance.rules.toJson(),
      'version': instance.version,
    };

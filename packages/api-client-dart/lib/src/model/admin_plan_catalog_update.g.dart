// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_plan_catalog_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminPlanCatalogUpdateCWProxy {
  AdminPlanCatalogUpdate plans(List<AdminPlanUpdate> plans);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPlanCatalogUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPlanCatalogUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminPlanCatalogUpdate call({List<AdminPlanUpdate> plans});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminPlanCatalogUpdate.copyWith(...)` or call `instanceOfAdminPlanCatalogUpdate.copyWith.fieldName(value)` for a single field.
class _$AdminPlanCatalogUpdateCWProxyImpl
    implements _$AdminPlanCatalogUpdateCWProxy {
  const _$AdminPlanCatalogUpdateCWProxyImpl(this._value);

  final AdminPlanCatalogUpdate _value;

  @override
  AdminPlanCatalogUpdate plans(List<AdminPlanUpdate> plans) =>
      call(plans: plans);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminPlanCatalogUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminPlanCatalogUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminPlanCatalogUpdate call({Object? plans = const $CopyWithPlaceholder()}) {
    return AdminPlanCatalogUpdate(
      plans: plans == const $CopyWithPlaceholder() || plans == null
          ? _value.plans
          // ignore: cast_nullable_to_non_nullable
          : plans as List<AdminPlanUpdate>,
    );
  }
}

extension $AdminPlanCatalogUpdateCopyWith on AdminPlanCatalogUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminPlanCatalogUpdate.copyWith(...)` or `instanceOfAdminPlanCatalogUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminPlanCatalogUpdateCWProxy get copyWith =>
      _$AdminPlanCatalogUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminPlanCatalogUpdate _$AdminPlanCatalogUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminPlanCatalogUpdate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['plans']);
  final val = AdminPlanCatalogUpdate(
    plans: $checkedConvert(
      'plans',
      (v) => (v as List<dynamic>)
          .map((e) => AdminPlanUpdate.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminPlanCatalogUpdateToJson(
  AdminPlanCatalogUpdate instance,
) => <String, dynamic>{'plans': instance.plans.map((e) => e.toJson()).toList()};

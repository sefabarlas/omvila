// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_credit_package_catalog_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCreditPackageCatalogUpdateCWProxy {
  AdminCreditPackageCatalogUpdate packages(List<AdminCreditPackage> packages);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditPackageCatalogUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditPackageCatalogUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCreditPackageCatalogUpdate call({List<AdminCreditPackage> packages});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCreditPackageCatalogUpdate.copyWith(...)` or call `instanceOfAdminCreditPackageCatalogUpdate.copyWith.fieldName(value)` for a single field.
class _$AdminCreditPackageCatalogUpdateCWProxyImpl
    implements _$AdminCreditPackageCatalogUpdateCWProxy {
  const _$AdminCreditPackageCatalogUpdateCWProxyImpl(this._value);

  final AdminCreditPackageCatalogUpdate _value;

  @override
  AdminCreditPackageCatalogUpdate packages(List<AdminCreditPackage> packages) =>
      call(packages: packages);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditPackageCatalogUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditPackageCatalogUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCreditPackageCatalogUpdate call({
    Object? packages = const $CopyWithPlaceholder(),
  }) {
    return AdminCreditPackageCatalogUpdate(
      packages: packages == const $CopyWithPlaceholder() || packages == null
          ? _value.packages
          // ignore: cast_nullable_to_non_nullable
          : packages as List<AdminCreditPackage>,
    );
  }
}

extension $AdminCreditPackageCatalogUpdateCopyWith
    on AdminCreditPackageCatalogUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCreditPackageCatalogUpdate.copyWith(...)` or `instanceOfAdminCreditPackageCatalogUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCreditPackageCatalogUpdateCWProxy get copyWith =>
      _$AdminCreditPackageCatalogUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCreditPackageCatalogUpdate _$AdminCreditPackageCatalogUpdateFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminCreditPackageCatalogUpdate', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['packages']);
  final val = AdminCreditPackageCatalogUpdate(
    packages: $checkedConvert(
      'packages',
      (v) => (v as List<dynamic>)
          .map((e) => AdminCreditPackage.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminCreditPackageCatalogUpdateToJson(
  AdminCreditPackageCatalogUpdate instance,
) => <String, dynamic>{
  'packages': instance.packages.map((e) => e.toJson()).toList(),
};

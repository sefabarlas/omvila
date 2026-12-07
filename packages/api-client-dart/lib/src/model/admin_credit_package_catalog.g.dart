// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_credit_package_catalog.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCreditPackageCatalogCWProxy {
  AdminCreditPackageCatalog packages(List<AdminCreditPackage> packages);

  AdminCreditPackageCatalog version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditPackageCatalog(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditPackageCatalog(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCreditPackageCatalog call({
    List<AdminCreditPackage> packages,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCreditPackageCatalog.copyWith(...)` or call `instanceOfAdminCreditPackageCatalog.copyWith.fieldName(value)` for a single field.
class _$AdminCreditPackageCatalogCWProxyImpl
    implements _$AdminCreditPackageCatalogCWProxy {
  const _$AdminCreditPackageCatalogCWProxyImpl(this._value);

  final AdminCreditPackageCatalog _value;

  @override
  AdminCreditPackageCatalog packages(List<AdminCreditPackage> packages) =>
      call(packages: packages);

  @override
  AdminCreditPackageCatalog version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditPackageCatalog(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditPackageCatalog(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCreditPackageCatalog call({
    Object? packages = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return AdminCreditPackageCatalog(
      packages: packages == const $CopyWithPlaceholder() || packages == null
          ? _value.packages
          // ignore: cast_nullable_to_non_nullable
          : packages as List<AdminCreditPackage>,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $AdminCreditPackageCatalogCopyWith on AdminCreditPackageCatalog {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCreditPackageCatalog.copyWith(...)` or `instanceOfAdminCreditPackageCatalog.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCreditPackageCatalogCWProxy get copyWith =>
      _$AdminCreditPackageCatalogCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCreditPackageCatalog _$AdminCreditPackageCatalogFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminCreditPackageCatalog', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['packages', 'version']);
  final val = AdminCreditPackageCatalog(
    packages: $checkedConvert(
      'packages',
      (v) => (v as List<dynamic>)
          .map((e) => AdminCreditPackage.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$AdminCreditPackageCatalogToJson(
  AdminCreditPackageCatalog instance,
) => <String, dynamic>{
  'packages': instance.packages.map((e) => e.toJson()).toList(),
  'version': instance.version,
};

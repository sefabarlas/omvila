// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_catalog_categories_inner.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicCatalogCategoriesInnerCWProxy {
  PublicCatalogCategoriesInner id(String id);

  PublicCatalogCategoriesInner name(String name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicCatalogCategoriesInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicCatalogCategoriesInner(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicCatalogCategoriesInner call({String id, String name});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicCatalogCategoriesInner.copyWith(...)` or call `instanceOfPublicCatalogCategoriesInner.copyWith.fieldName(value)` for a single field.
class _$PublicCatalogCategoriesInnerCWProxyImpl
    implements _$PublicCatalogCategoriesInnerCWProxy {
  const _$PublicCatalogCategoriesInnerCWProxyImpl(this._value);

  final PublicCatalogCategoriesInner _value;

  @override
  PublicCatalogCategoriesInner id(String id) => call(id: id);

  @override
  PublicCatalogCategoriesInner name(String name) => call(name: name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicCatalogCategoriesInner(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicCatalogCategoriesInner(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicCatalogCategoriesInner call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return PublicCatalogCategoriesInner(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
    );
  }
}

extension $PublicCatalogCategoriesInnerCopyWith
    on PublicCatalogCategoriesInner {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicCatalogCategoriesInner.copyWith(...)` or `instanceOfPublicCatalogCategoriesInner.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicCatalogCategoriesInnerCWProxy get copyWith =>
      _$PublicCatalogCategoriesInnerCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicCatalogCategoriesInner _$PublicCatalogCategoriesInnerFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicCatalogCategoriesInner', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['id', 'name']);
  final val = PublicCatalogCategoriesInner(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$PublicCatalogCategoriesInnerToJson(
  PublicCatalogCategoriesInner instance,
) => <String, dynamic>{'id': instance.id, 'name': instance.name};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_ref.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandRefCWProxy {
  AdminBrandRef id(String id);

  AdminBrandRef name(String name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandRef(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandRef call({String id, String name});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandRef.copyWith(...)` or call `instanceOfAdminBrandRef.copyWith.fieldName(value)` for a single field.
class _$AdminBrandRefCWProxyImpl implements _$AdminBrandRefCWProxy {
  const _$AdminBrandRefCWProxyImpl(this._value);

  final AdminBrandRef _value;

  @override
  AdminBrandRef id(String id) => call(id: id);

  @override
  AdminBrandRef name(String name) => call(name: name);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandRef(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandRef call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandRef(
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

extension $AdminBrandRefCopyWith on AdminBrandRef {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandRef.copyWith(...)` or `instanceOfAdminBrandRef.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandRefCWProxy get copyWith => _$AdminBrandRefCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandRef _$AdminBrandRefFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminBrandRef', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name']);
      final val = AdminBrandRef(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminBrandRefToJson(AdminBrandRef instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_brand_ref.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeBrandRefCWProxy {
  MeBrandRef id(String id);

  MeBrandRef name(String name);

  MeBrandRef slug(String slug);

  MeBrandRef logoUrl(String? logoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeBrandRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeBrandRef(...).copyWith(id: 12, name: "My name")
  /// ```
  MeBrandRef call({String id, String name, String slug, String? logoUrl});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeBrandRef.copyWith(...)` or call `instanceOfMeBrandRef.copyWith.fieldName(value)` for a single field.
class _$MeBrandRefCWProxyImpl implements _$MeBrandRefCWProxy {
  const _$MeBrandRefCWProxyImpl(this._value);

  final MeBrandRef _value;

  @override
  MeBrandRef id(String id) => call(id: id);

  @override
  MeBrandRef name(String name) => call(name: name);

  @override
  MeBrandRef slug(String slug) => call(slug: slug);

  @override
  MeBrandRef logoUrl(String? logoUrl) => call(logoUrl: logoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeBrandRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeBrandRef(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeBrandRef call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? logoUrl = const $CopyWithPlaceholder(),
  }) {
    return MeBrandRef(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      slug: slug == const $CopyWithPlaceholder() || slug == null
          ? _value.slug
          // ignore: cast_nullable_to_non_nullable
          : slug as String,
      logoUrl: logoUrl == const $CopyWithPlaceholder()
          ? _value.logoUrl
          // ignore: cast_nullable_to_non_nullable
          : logoUrl as String?,
    );
  }
}

extension $MeBrandRefCopyWith on MeBrandRef {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeBrandRef.copyWith(...)` or `instanceOfMeBrandRef.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeBrandRefCWProxy get copyWith => _$MeBrandRefCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeBrandRef _$MeBrandRefFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeBrandRef', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'slug']);
      final val = MeBrandRef(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        slug: $checkedConvert('slug', (v) => v as String),
        logoUrl: $checkedConvert('logoUrl', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$MeBrandRefToJson(MeBrandRef instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'logoUrl': ?instance.logoUrl,
    };

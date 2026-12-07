// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_waitlist_offer_brand.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicWaitlistOfferBrandCWProxy {
  PublicWaitlistOfferBrand name(String name);

  PublicWaitlistOfferBrand slug(String slug);

  PublicWaitlistOfferBrand logoUrl(String? logoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicWaitlistOfferBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicWaitlistOfferBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicWaitlistOfferBrand call({String name, String slug, String? logoUrl});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicWaitlistOfferBrand.copyWith(...)` or call `instanceOfPublicWaitlistOfferBrand.copyWith.fieldName(value)` for a single field.
class _$PublicWaitlistOfferBrandCWProxyImpl
    implements _$PublicWaitlistOfferBrandCWProxy {
  const _$PublicWaitlistOfferBrandCWProxyImpl(this._value);

  final PublicWaitlistOfferBrand _value;

  @override
  PublicWaitlistOfferBrand name(String name) => call(name: name);

  @override
  PublicWaitlistOfferBrand slug(String slug) => call(slug: slug);

  @override
  PublicWaitlistOfferBrand logoUrl(String? logoUrl) => call(logoUrl: logoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicWaitlistOfferBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicWaitlistOfferBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicWaitlistOfferBrand call({
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? logoUrl = const $CopyWithPlaceholder(),
  }) {
    return PublicWaitlistOfferBrand(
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

extension $PublicWaitlistOfferBrandCopyWith on PublicWaitlistOfferBrand {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicWaitlistOfferBrand.copyWith(...)` or `instanceOfPublicWaitlistOfferBrand.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicWaitlistOfferBrandCWProxy get copyWith =>
      _$PublicWaitlistOfferBrandCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicWaitlistOfferBrand _$PublicWaitlistOfferBrandFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicWaitlistOfferBrand', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'slug']);
  final val = PublicWaitlistOfferBrand(
    name: $checkedConvert('name', (v) => v as String),
    slug: $checkedConvert('slug', (v) => v as String),
    logoUrl: $checkedConvert('logoUrl', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PublicWaitlistOfferBrandToJson(
  PublicWaitlistOfferBrand instance,
) => <String, dynamic>{
  'name': instance.name,
  'slug': instance.slug,
  'logoUrl': ?instance.logoUrl,
};

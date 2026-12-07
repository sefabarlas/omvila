// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_review_invite_brand.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicReviewInviteBrandCWProxy {
  PublicReviewInviteBrand name(String name);

  PublicReviewInviteBrand slug(String slug);

  PublicReviewInviteBrand logoUrl(String? logoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicReviewInviteBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicReviewInviteBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicReviewInviteBrand call({String name, String slug, String? logoUrl});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicReviewInviteBrand.copyWith(...)` or call `instanceOfPublicReviewInviteBrand.copyWith.fieldName(value)` for a single field.
class _$PublicReviewInviteBrandCWProxyImpl
    implements _$PublicReviewInviteBrandCWProxy {
  const _$PublicReviewInviteBrandCWProxyImpl(this._value);

  final PublicReviewInviteBrand _value;

  @override
  PublicReviewInviteBrand name(String name) => call(name: name);

  @override
  PublicReviewInviteBrand slug(String slug) => call(slug: slug);

  @override
  PublicReviewInviteBrand logoUrl(String? logoUrl) => call(logoUrl: logoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicReviewInviteBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicReviewInviteBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicReviewInviteBrand call({
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? logoUrl = const $CopyWithPlaceholder(),
  }) {
    return PublicReviewInviteBrand(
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

extension $PublicReviewInviteBrandCopyWith on PublicReviewInviteBrand {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicReviewInviteBrand.copyWith(...)` or `instanceOfPublicReviewInviteBrand.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicReviewInviteBrandCWProxy get copyWith =>
      _$PublicReviewInviteBrandCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicReviewInviteBrand _$PublicReviewInviteBrandFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicReviewInviteBrand', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'slug']);
  final val = PublicReviewInviteBrand(
    name: $checkedConvert('name', (v) => v as String),
    slug: $checkedConvert('slug', (v) => v as String),
    logoUrl: $checkedConvert('logoUrl', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PublicReviewInviteBrandToJson(
  PublicReviewInviteBrand instance,
) => <String, dynamic>{
  'name': instance.name,
  'slug': instance.slug,
  'logoUrl': ?instance.logoUrl,
};

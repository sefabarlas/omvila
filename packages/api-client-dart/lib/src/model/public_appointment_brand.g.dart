// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_appointment_brand.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicAppointmentBrandCWProxy {
  PublicAppointmentBrand name(String name);

  PublicAppointmentBrand slug(String slug);

  PublicAppointmentBrand logoUrl(String? logoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicAppointmentBrand call({String name, String slug, String? logoUrl});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicAppointmentBrand.copyWith(...)` or call `instanceOfPublicAppointmentBrand.copyWith.fieldName(value)` for a single field.
class _$PublicAppointmentBrandCWProxyImpl
    implements _$PublicAppointmentBrandCWProxy {
  const _$PublicAppointmentBrandCWProxyImpl(this._value);

  final PublicAppointmentBrand _value;

  @override
  PublicAppointmentBrand name(String name) => call(name: name);

  @override
  PublicAppointmentBrand slug(String slug) => call(slug: slug);

  @override
  PublicAppointmentBrand logoUrl(String? logoUrl) => call(logoUrl: logoUrl);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicAppointmentBrand call({
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? logoUrl = const $CopyWithPlaceholder(),
  }) {
    return PublicAppointmentBrand(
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

extension $PublicAppointmentBrandCopyWith on PublicAppointmentBrand {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicAppointmentBrand.copyWith(...)` or `instanceOfPublicAppointmentBrand.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicAppointmentBrandCWProxy get copyWith =>
      _$PublicAppointmentBrandCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicAppointmentBrand _$PublicAppointmentBrandFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicAppointmentBrand', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['name', 'slug']);
  final val = PublicAppointmentBrand(
    name: $checkedConvert('name', (v) => v as String),
    slug: $checkedConvert('slug', (v) => v as String),
    logoUrl: $checkedConvert('logoUrl', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$PublicAppointmentBrandToJson(
  PublicAppointmentBrand instance,
) => <String, dynamic>{
  'name': instance.name,
  'slug': instance.slug,
  'logoUrl': ?instance.logoUrl,
};

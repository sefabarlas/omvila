// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_session_brand.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageSessionBrandCWProxy {
  ManageSessionBrand id(String id);

  ManageSessionBrand name(String name);

  ManageSessionBrand slug(String slug);

  ManageSessionBrand logoUrl(String? logoUrl);

  ManageSessionBrand status(ManageSessionBrandStatusEnum status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSessionBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSessionBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageSessionBrand call({
    String id,
    String name,
    String slug,
    String? logoUrl,
    ManageSessionBrandStatusEnum status,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageSessionBrand.copyWith(...)` or call `instanceOfManageSessionBrand.copyWith.fieldName(value)` for a single field.
class _$ManageSessionBrandCWProxyImpl implements _$ManageSessionBrandCWProxy {
  const _$ManageSessionBrandCWProxyImpl(this._value);

  final ManageSessionBrand _value;

  @override
  ManageSessionBrand id(String id) => call(id: id);

  @override
  ManageSessionBrand name(String name) => call(name: name);

  @override
  ManageSessionBrand slug(String slug) => call(slug: slug);

  @override
  ManageSessionBrand logoUrl(String? logoUrl) => call(logoUrl: logoUrl);

  @override
  ManageSessionBrand status(ManageSessionBrandStatusEnum status) =>
      call(status: status);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageSessionBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageSessionBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageSessionBrand call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? logoUrl = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
  }) {
    return ManageSessionBrand(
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
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as ManageSessionBrandStatusEnum,
    );
  }
}

extension $ManageSessionBrandCopyWith on ManageSessionBrand {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageSessionBrand.copyWith(...)` or `instanceOfManageSessionBrand.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageSessionBrandCWProxy get copyWith =>
      _$ManageSessionBrandCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageSessionBrand _$ManageSessionBrandFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageSessionBrand', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'name', 'slug', 'status']);
      final val = ManageSessionBrand(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        slug: $checkedConvert('slug', (v) => v as String),
        logoUrl: $checkedConvert('logoUrl', (v) => v as String?),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$ManageSessionBrandStatusEnumEnumMap,
            v,
            unknownValue: ManageSessionBrandStatusEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageSessionBrandToJson(ManageSessionBrand instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'logoUrl': ?instance.logoUrl,
      'status': _$ManageSessionBrandStatusEnumEnumMap[instance.status]!,
    };

const _$ManageSessionBrandStatusEnumEnumMap = {
  ManageSessionBrandStatusEnum.onboarding: 'Onboarding',
  ManageSessionBrandStatusEnum.active: 'Active',
  ManageSessionBrandStatusEnum.suspended: 'Suspended',
  ManageSessionBrandStatusEnum.archived: 'Archived',
  ManageSessionBrandStatusEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};

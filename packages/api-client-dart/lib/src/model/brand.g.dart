// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BrandCWProxy {
  Brand id(String id);

  Brand name(String name);

  Brand slug(String slug);

  Brand industryCode(IndustryCode industryCode);

  Brand status(BrandStatusEnum status);

  Brand shortDescription(String? shortDescription);

  Brand logoUrl(String? logoUrl);

  Brand phone(String? phone);

  Brand email(String? email);

  Brand instagram(String? instagram);

  Brand website(String? website);

  Brand legalName(String? legalName);

  Brand taxOffice(String? taxOffice);

  Brand taxNumber(String? taxNumber);

  Brand gallery(List<GalleryPhoto>? gallery);

  Brand version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Brand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Brand(...).copyWith(id: 12, name: "My name")
  /// ```
  Brand call({
    String id,
    String name,
    String slug,
    IndustryCode industryCode,
    BrandStatusEnum status,
    String? shortDescription,
    String? logoUrl,
    String? phone,
    String? email,
    String? instagram,
    String? website,
    String? legalName,
    String? taxOffice,
    String? taxNumber,
    List<GalleryPhoto>? gallery,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBrand.copyWith(...)` or call `instanceOfBrand.copyWith.fieldName(value)` for a single field.
class _$BrandCWProxyImpl implements _$BrandCWProxy {
  const _$BrandCWProxyImpl(this._value);

  final Brand _value;

  @override
  Brand id(String id) => call(id: id);

  @override
  Brand name(String name) => call(name: name);

  @override
  Brand slug(String slug) => call(slug: slug);

  @override
  Brand industryCode(IndustryCode industryCode) =>
      call(industryCode: industryCode);

  @override
  Brand status(BrandStatusEnum status) => call(status: status);

  @override
  Brand shortDescription(String? shortDescription) =>
      call(shortDescription: shortDescription);

  @override
  Brand logoUrl(String? logoUrl) => call(logoUrl: logoUrl);

  @override
  Brand phone(String? phone) => call(phone: phone);

  @override
  Brand email(String? email) => call(email: email);

  @override
  Brand instagram(String? instagram) => call(instagram: instagram);

  @override
  Brand website(String? website) => call(website: website);

  @override
  Brand legalName(String? legalName) => call(legalName: legalName);

  @override
  Brand taxOffice(String? taxOffice) => call(taxOffice: taxOffice);

  @override
  Brand taxNumber(String? taxNumber) => call(taxNumber: taxNumber);

  @override
  Brand gallery(List<GalleryPhoto>? gallery) => call(gallery: gallery);

  @override
  Brand version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `Brand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// Brand(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  Brand call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? industryCode = const $CopyWithPlaceholder(),
    Object? status = const $CopyWithPlaceholder(),
    Object? shortDescription = const $CopyWithPlaceholder(),
    Object? logoUrl = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? instagram = const $CopyWithPlaceholder(),
    Object? website = const $CopyWithPlaceholder(),
    Object? legalName = const $CopyWithPlaceholder(),
    Object? taxOffice = const $CopyWithPlaceholder(),
    Object? taxNumber = const $CopyWithPlaceholder(),
    Object? gallery = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return Brand(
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
      industryCode:
          industryCode == const $CopyWithPlaceholder() || industryCode == null
          ? _value.industryCode
          // ignore: cast_nullable_to_non_nullable
          : industryCode as IndustryCode,
      status: status == const $CopyWithPlaceholder() || status == null
          ? _value.status
          // ignore: cast_nullable_to_non_nullable
          : status as BrandStatusEnum,
      shortDescription: shortDescription == const $CopyWithPlaceholder()
          ? _value.shortDescription
          // ignore: cast_nullable_to_non_nullable
          : shortDescription as String?,
      logoUrl: logoUrl == const $CopyWithPlaceholder()
          ? _value.logoUrl
          // ignore: cast_nullable_to_non_nullable
          : logoUrl as String?,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String?,
      instagram: instagram == const $CopyWithPlaceholder()
          ? _value.instagram
          // ignore: cast_nullable_to_non_nullable
          : instagram as String?,
      website: website == const $CopyWithPlaceholder()
          ? _value.website
          // ignore: cast_nullable_to_non_nullable
          : website as String?,
      legalName: legalName == const $CopyWithPlaceholder()
          ? _value.legalName
          // ignore: cast_nullable_to_non_nullable
          : legalName as String?,
      taxOffice: taxOffice == const $CopyWithPlaceholder()
          ? _value.taxOffice
          // ignore: cast_nullable_to_non_nullable
          : taxOffice as String?,
      taxNumber: taxNumber == const $CopyWithPlaceholder()
          ? _value.taxNumber
          // ignore: cast_nullable_to_non_nullable
          : taxNumber as String?,
      gallery: gallery == const $CopyWithPlaceholder()
          ? _value.gallery
          // ignore: cast_nullable_to_non_nullable
          : gallery as List<GalleryPhoto>?,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $BrandCopyWith on Brand {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBrand.copyWith(...)` or `instanceOfBrand.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BrandCWProxy get copyWith => _$BrandCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Brand _$BrandFromJson(Map<String, dynamic> json) =>
    $checkedCreate('Brand', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'name',
          'slug',
          'industryCode',
          'status',
          'version',
        ],
      );
      final val = Brand(
        id: $checkedConvert('id', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        slug: $checkedConvert('slug', (v) => v as String),
        industryCode: $checkedConvert(
          'industryCode',
          (v) => $enumDecode(
            _$IndustryCodeEnumMap,
            v,
            unknownValue: IndustryCode.unknownDefaultOpenApi,
          ),
        ),
        status: $checkedConvert(
          'status',
          (v) => $enumDecode(
            _$BrandStatusEnumEnumMap,
            v,
            unknownValue: BrandStatusEnum.unknownDefaultOpenApi,
          ),
        ),
        shortDescription: $checkedConvert(
          'shortDescription',
          (v) => v as String?,
        ),
        logoUrl: $checkedConvert('logoUrl', (v) => v as String?),
        phone: $checkedConvert('phone', (v) => v as String?),
        email: $checkedConvert('email', (v) => v as String?),
        instagram: $checkedConvert('instagram', (v) => v as String?),
        website: $checkedConvert('website', (v) => v as String?),
        legalName: $checkedConvert('legalName', (v) => v as String?),
        taxOffice: $checkedConvert('taxOffice', (v) => v as String?),
        taxNumber: $checkedConvert('taxNumber', (v) => v as String?),
        gallery: $checkedConvert(
          'gallery',
          (v) => (v as List<dynamic>?)
              ?.map((e) => GalleryPhoto.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        version: $checkedConvert('version', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$BrandToJson(Brand instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'slug': instance.slug,
  'industryCode': _$IndustryCodeEnumMap[instance.industryCode]!,
  'status': _$BrandStatusEnumEnumMap[instance.status]!,
  'shortDescription': ?instance.shortDescription,
  'logoUrl': ?instance.logoUrl,
  'phone': ?instance.phone,
  'email': ?instance.email,
  'instagram': ?instance.instagram,
  'website': ?instance.website,
  'legalName': ?instance.legalName,
  'taxOffice': ?instance.taxOffice,
  'taxNumber': ?instance.taxNumber,
  'gallery': ?instance.gallery?.map((e) => e.toJson()).toList(),
  'version': instance.version,
};

const _$IndustryCodeEnumMap = {
  IndustryCode.barber: 'barber',
  IndustryCode.hairSalon: 'hair_salon',
  IndustryCode.beauty: 'beauty',
  IndustryCode.spa: 'spa',
  IndustryCode.nail: 'nail',
  IndustryCode.dietitian: 'dietitian',
  IndustryCode.tattoo: 'tattoo',
  IndustryCode.petGrooming: 'pet_grooming',
  IndustryCode.personalTraining: 'personal_training',
  IndustryCode.tutoring: 'tutoring',
  IndustryCode.photography: 'photography',
  IndustryCode.consulting: 'consulting',
  IndustryCode.other: 'other',
  IndustryCode.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$BrandStatusEnumEnumMap = {
  BrandStatusEnum.onboarding: 'Onboarding',
  BrandStatusEnum.active: 'Active',
  BrandStatusEnum.suspended: 'Suspended',
  BrandStatusEnum.archived: 'Archived',
  BrandStatusEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

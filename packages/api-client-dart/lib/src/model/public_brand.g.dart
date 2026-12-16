// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_brand.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicBrandCWProxy {
  PublicBrand id(String id);

  PublicBrand name(String name);

  PublicBrand slug(String slug);

  PublicBrand shortDescription(String? shortDescription);

  PublicBrand logoUrl(String? logoUrl);

  PublicBrand gallery(List<GalleryPhoto>? gallery);

  PublicBrand industryLabel(String? industryLabel);

  PublicBrand coverColor(PublicBrandCoverColorEnum coverColor);

  PublicBrand showPrices(bool showPrices);

  PublicBrand bookingEnabled(bool bookingEnabled);

  PublicBrand messageChannels(MessageChannels? messageChannels);

  PublicBrand privacyNoticeVersion(String? privacyNoticeVersion);

  PublicBrand rating(PublicBrandRating? rating);

  PublicBrand branches(List<PublicBrandBranchesInner> branches);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicBrand call({
    String id,
    String name,
    String slug,
    String? shortDescription,
    String? logoUrl,
    List<GalleryPhoto>? gallery,
    String? industryLabel,
    PublicBrandCoverColorEnum coverColor,
    bool showPrices,
    bool bookingEnabled,
    MessageChannels? messageChannels,
    String? privacyNoticeVersion,
    PublicBrandRating? rating,
    List<PublicBrandBranchesInner> branches,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicBrand.copyWith(...)` or call `instanceOfPublicBrand.copyWith.fieldName(value)` for a single field.
class _$PublicBrandCWProxyImpl implements _$PublicBrandCWProxy {
  const _$PublicBrandCWProxyImpl(this._value);

  final PublicBrand _value;

  @override
  PublicBrand id(String id) => call(id: id);

  @override
  PublicBrand name(String name) => call(name: name);

  @override
  PublicBrand slug(String slug) => call(slug: slug);

  @override
  PublicBrand shortDescription(String? shortDescription) =>
      call(shortDescription: shortDescription);

  @override
  PublicBrand logoUrl(String? logoUrl) => call(logoUrl: logoUrl);

  @override
  PublicBrand gallery(List<GalleryPhoto>? gallery) => call(gallery: gallery);

  @override
  PublicBrand industryLabel(String? industryLabel) =>
      call(industryLabel: industryLabel);

  @override
  PublicBrand coverColor(PublicBrandCoverColorEnum coverColor) =>
      call(coverColor: coverColor);

  @override
  PublicBrand showPrices(bool showPrices) => call(showPrices: showPrices);

  @override
  PublicBrand bookingEnabled(bool bookingEnabled) =>
      call(bookingEnabled: bookingEnabled);

  @override
  PublicBrand messageChannels(MessageChannels? messageChannels) =>
      call(messageChannels: messageChannels);

  @override
  PublicBrand privacyNoticeVersion(String? privacyNoticeVersion) =>
      call(privacyNoticeVersion: privacyNoticeVersion);

  @override
  PublicBrand rating(PublicBrandRating? rating) => call(rating: rating);

  @override
  PublicBrand branches(List<PublicBrandBranchesInner> branches) =>
      call(branches: branches);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicBrand(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicBrand(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicBrand call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? slug = const $CopyWithPlaceholder(),
    Object? shortDescription = const $CopyWithPlaceholder(),
    Object? logoUrl = const $CopyWithPlaceholder(),
    Object? gallery = const $CopyWithPlaceholder(),
    Object? industryLabel = const $CopyWithPlaceholder(),
    Object? coverColor = const $CopyWithPlaceholder(),
    Object? showPrices = const $CopyWithPlaceholder(),
    Object? bookingEnabled = const $CopyWithPlaceholder(),
    Object? messageChannels = const $CopyWithPlaceholder(),
    Object? privacyNoticeVersion = const $CopyWithPlaceholder(),
    Object? rating = const $CopyWithPlaceholder(),
    Object? branches = const $CopyWithPlaceholder(),
  }) {
    return PublicBrand(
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
      shortDescription: shortDescription == const $CopyWithPlaceholder()
          ? _value.shortDescription
          // ignore: cast_nullable_to_non_nullable
          : shortDescription as String?,
      logoUrl: logoUrl == const $CopyWithPlaceholder()
          ? _value.logoUrl
          // ignore: cast_nullable_to_non_nullable
          : logoUrl as String?,
      gallery: gallery == const $CopyWithPlaceholder()
          ? _value.gallery
          // ignore: cast_nullable_to_non_nullable
          : gallery as List<GalleryPhoto>?,
      industryLabel: industryLabel == const $CopyWithPlaceholder()
          ? _value.industryLabel
          // ignore: cast_nullable_to_non_nullable
          : industryLabel as String?,
      coverColor:
          coverColor == const $CopyWithPlaceholder() || coverColor == null
          ? _value.coverColor
          // ignore: cast_nullable_to_non_nullable
          : coverColor as PublicBrandCoverColorEnum,
      showPrices:
          showPrices == const $CopyWithPlaceholder() || showPrices == null
          ? _value.showPrices
          // ignore: cast_nullable_to_non_nullable
          : showPrices as bool,
      bookingEnabled:
          bookingEnabled == const $CopyWithPlaceholder() ||
              bookingEnabled == null
          ? _value.bookingEnabled
          // ignore: cast_nullable_to_non_nullable
          : bookingEnabled as bool,
      messageChannels: messageChannels == const $CopyWithPlaceholder()
          ? _value.messageChannels
          // ignore: cast_nullable_to_non_nullable
          : messageChannels as MessageChannels?,
      privacyNoticeVersion: privacyNoticeVersion == const $CopyWithPlaceholder()
          ? _value.privacyNoticeVersion
          // ignore: cast_nullable_to_non_nullable
          : privacyNoticeVersion as String?,
      rating: rating == const $CopyWithPlaceholder()
          ? _value.rating
          // ignore: cast_nullable_to_non_nullable
          : rating as PublicBrandRating?,
      branches: branches == const $CopyWithPlaceholder() || branches == null
          ? _value.branches
          // ignore: cast_nullable_to_non_nullable
          : branches as List<PublicBrandBranchesInner>,
    );
  }
}

extension $PublicBrandCopyWith on PublicBrand {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicBrand.copyWith(...)` or `instanceOfPublicBrand.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicBrandCWProxy get copyWith => _$PublicBrandCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicBrand _$PublicBrandFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicBrand', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'slug',
      'coverColor',
      'showPrices',
      'bookingEnabled',
      'branches',
    ],
  );
  final val = PublicBrand(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    slug: $checkedConvert('slug', (v) => v as String),
    shortDescription: $checkedConvert('shortDescription', (v) => v as String?),
    logoUrl: $checkedConvert('logoUrl', (v) => v as String?),
    gallery: $checkedConvert(
      'gallery',
      (v) => (v as List<dynamic>?)
          ?.map((e) => GalleryPhoto.fromJson(e as Map<String, dynamic>))
          .toList(),
    ),
    industryLabel: $checkedConvert('industryLabel', (v) => v as String?),
    coverColor: $checkedConvert(
      'coverColor',
      (v) => $enumDecode(
        _$PublicBrandCoverColorEnumEnumMap,
        v,
        unknownValue: PublicBrandCoverColorEnum.unknownDefaultOpenApi,
      ),
    ),
    showPrices: $checkedConvert('showPrices', (v) => v as bool),
    bookingEnabled: $checkedConvert('bookingEnabled', (v) => v as bool),
    messageChannels: $checkedConvert(
      'messageChannels',
      (v) => v == null
          ? null
          : MessageChannels.fromJson(v as Map<String, dynamic>),
    ),
    privacyNoticeVersion: $checkedConvert(
      'privacyNoticeVersion',
      (v) => v as String?,
    ),
    rating: $checkedConvert(
      'rating',
      (v) => v == null
          ? null
          : PublicBrandRating.fromJson(v as Map<String, dynamic>),
    ),
    branches: $checkedConvert(
      'branches',
      (v) => (v as List<dynamic>)
          .map(
            (e) => PublicBrandBranchesInner.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
  );
  return val;
});

Map<String, dynamic> _$PublicBrandToJson(PublicBrand instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'slug': instance.slug,
      'shortDescription': ?instance.shortDescription,
      'logoUrl': ?instance.logoUrl,
      'gallery': ?instance.gallery?.map((e) => e.toJson()).toList(),
      'industryLabel': ?instance.industryLabel,
      'coverColor': _$PublicBrandCoverColorEnumEnumMap[instance.coverColor]!,
      'showPrices': instance.showPrices,
      'bookingEnabled': instance.bookingEnabled,
      'messageChannels': ?instance.messageChannels?.toJson(),
      'privacyNoticeVersion': ?instance.privacyNoticeVersion,
      'rating': ?instance.rating?.toJson(),
      'branches': instance.branches.map((e) => e.toJson()).toList(),
    };

const _$PublicBrandCoverColorEnumEnumMap = {
  PublicBrandCoverColorEnum.petrol: 'petrol',
  PublicBrandCoverColorEnum.mercan: 'mercan',
  PublicBrandCoverColorEnum.kum: 'kum',
  PublicBrandCoverColorEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};

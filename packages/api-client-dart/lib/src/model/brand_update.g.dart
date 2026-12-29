// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brand_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$BrandUpdateCWProxy {
  BrandUpdate name(String? name);

  BrandUpdate industryCode(IndustryCode? industryCode);

  BrandUpdate shortDescription(String? shortDescription);

  BrandUpdate phone(String? phone);

  BrandUpdate email(String? email);

  BrandUpdate instagram(String? instagram);

  BrandUpdate website(String? website);

  BrandUpdate legalName(String? legalName);

  BrandUpdate taxOffice(String? taxOffice);

  BrandUpdate taxNumber(String? taxNumber);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BrandUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BrandUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  BrandUpdate call({
    String? name,
    IndustryCode? industryCode,
    String? shortDescription,
    String? phone,
    String? email,
    String? instagram,
    String? website,
    String? legalName,
    String? taxOffice,
    String? taxNumber,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfBrandUpdate.copyWith(...)` or call `instanceOfBrandUpdate.copyWith.fieldName(value)` for a single field.
class _$BrandUpdateCWProxyImpl implements _$BrandUpdateCWProxy {
  const _$BrandUpdateCWProxyImpl(this._value);

  final BrandUpdate _value;

  @override
  BrandUpdate name(String? name) => call(name: name);

  @override
  BrandUpdate industryCode(IndustryCode? industryCode) =>
      call(industryCode: industryCode);

  @override
  BrandUpdate shortDescription(String? shortDescription) =>
      call(shortDescription: shortDescription);

  @override
  BrandUpdate phone(String? phone) => call(phone: phone);

  @override
  BrandUpdate email(String? email) => call(email: email);

  @override
  BrandUpdate instagram(String? instagram) => call(instagram: instagram);

  @override
  BrandUpdate website(String? website) => call(website: website);

  @override
  BrandUpdate legalName(String? legalName) => call(legalName: legalName);

  @override
  BrandUpdate taxOffice(String? taxOffice) => call(taxOffice: taxOffice);

  @override
  BrandUpdate taxNumber(String? taxNumber) => call(taxNumber: taxNumber);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `BrandUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// BrandUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  BrandUpdate call({
    Object? name = const $CopyWithPlaceholder(),
    Object? industryCode = const $CopyWithPlaceholder(),
    Object? shortDescription = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? instagram = const $CopyWithPlaceholder(),
    Object? website = const $CopyWithPlaceholder(),
    Object? legalName = const $CopyWithPlaceholder(),
    Object? taxOffice = const $CopyWithPlaceholder(),
    Object? taxNumber = const $CopyWithPlaceholder(),
  }) {
    return BrandUpdate(
      name: name == const $CopyWithPlaceholder()
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String?,
      industryCode: industryCode == const $CopyWithPlaceholder()
          ? _value.industryCode
          // ignore: cast_nullable_to_non_nullable
          : industryCode as IndustryCode?,
      shortDescription: shortDescription == const $CopyWithPlaceholder()
          ? _value.shortDescription
          // ignore: cast_nullable_to_non_nullable
          : shortDescription as String?,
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
    );
  }
}

extension $BrandUpdateCopyWith on BrandUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfBrandUpdate.copyWith(...)` or `instanceOfBrandUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$BrandUpdateCWProxy get copyWith => _$BrandUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BrandUpdate _$BrandUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('BrandUpdate', json, ($checkedConvert) {
      final val = BrandUpdate(
        name: $checkedConvert('name', (v) => v as String?),
        industryCode: $checkedConvert(
          'industryCode',
          (v) => $enumDecodeNullable(
            _$IndustryCodeEnumMap,
            v,
            unknownValue: IndustryCode.unknownDefaultOpenApi,
          ),
        ),
        shortDescription: $checkedConvert(
          'shortDescription',
          (v) => v as String?,
        ),
        phone: $checkedConvert('phone', (v) => v as String?),
        email: $checkedConvert('email', (v) => v as String?),
        instagram: $checkedConvert('instagram', (v) => v as String?),
        website: $checkedConvert('website', (v) => v as String?),
        legalName: $checkedConvert('legalName', (v) => v as String?),
        taxOffice: $checkedConvert('taxOffice', (v) => v as String?),
        taxNumber: $checkedConvert('taxNumber', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$BrandUpdateToJson(BrandUpdate instance) =>
    <String, dynamic>{
      'name': ?instance.name,
      'industryCode': ?_$IndustryCodeEnumMap[instance.industryCode],
      'shortDescription': instance.shortDescription,
      'phone': instance.phone,
      'email': instance.email,
      'instagram': instance.instagram,
      'website': instance.website,
      'legalName': instance.legalName,
      'taxOffice': instance.taxOffice,
      'taxNumber': instance.taxNumber,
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

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_profile.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeProfileCWProxy {
  MeProfile id(String id);

  MeProfile fullName(String? fullName);

  MeProfile reviewerDisplayName(String? reviewerDisplayName);

  MeProfile phone(String phone);

  MeProfile email(String? email);

  MeProfile language(MeLanguage language);

  MeProfile messageChannels(MessageChannels? messageChannels);

  MeProfile version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeProfile(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeProfile(...).copyWith(id: 12, name: "My name")
  /// ```
  MeProfile call({
    String id,
    String? fullName,
    String? reviewerDisplayName,
    String phone,
    String? email,
    MeLanguage language,
    MessageChannels? messageChannels,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeProfile.copyWith(...)` or call `instanceOfMeProfile.copyWith.fieldName(value)` for a single field.
class _$MeProfileCWProxyImpl implements _$MeProfileCWProxy {
  const _$MeProfileCWProxyImpl(this._value);

  final MeProfile _value;

  @override
  MeProfile id(String id) => call(id: id);

  @override
  MeProfile fullName(String? fullName) => call(fullName: fullName);

  @override
  MeProfile reviewerDisplayName(String? reviewerDisplayName) =>
      call(reviewerDisplayName: reviewerDisplayName);

  @override
  MeProfile phone(String phone) => call(phone: phone);

  @override
  MeProfile email(String? email) => call(email: email);

  @override
  MeProfile language(MeLanguage language) => call(language: language);

  @override
  MeProfile messageChannels(MessageChannels? messageChannels) =>
      call(messageChannels: messageChannels);

  @override
  MeProfile version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeProfile(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeProfile(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeProfile call({
    Object? id = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? reviewerDisplayName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? language = const $CopyWithPlaceholder(),
    Object? messageChannels = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return MeProfile(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      fullName: fullName == const $CopyWithPlaceholder()
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String?,
      reviewerDisplayName: reviewerDisplayName == const $CopyWithPlaceholder()
          ? _value.reviewerDisplayName
          // ignore: cast_nullable_to_non_nullable
          : reviewerDisplayName as String?,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String?,
      language: language == const $CopyWithPlaceholder() || language == null
          ? _value.language
          // ignore: cast_nullable_to_non_nullable
          : language as MeLanguage,
      messageChannels: messageChannels == const $CopyWithPlaceholder()
          ? _value.messageChannels
          // ignore: cast_nullable_to_non_nullable
          : messageChannels as MessageChannels?,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $MeProfileCopyWith on MeProfile {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeProfile.copyWith(...)` or `instanceOfMeProfile.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeProfileCWProxy get copyWith => _$MeProfileCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeProfile _$MeProfileFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeProfile', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'id',
          'fullName',
          'reviewerDisplayName',
          'phone',
          'email',
          'language',
          'version',
        ],
      );
      final val = MeProfile(
        id: $checkedConvert('id', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String?),
        reviewerDisplayName: $checkedConvert(
          'reviewerDisplayName',
          (v) => v as String?,
        ),
        phone: $checkedConvert('phone', (v) => v as String),
        email: $checkedConvert('email', (v) => v as String?),
        language: $checkedConvert(
          'language',
          (v) => $enumDecode(
            _$MeLanguageEnumMap,
            v,
            unknownValue: MeLanguage.unknownDefaultOpenApi,
          ),
        ),
        messageChannels: $checkedConvert(
          'messageChannels',
          (v) => v == null
              ? null
              : MessageChannels.fromJson(v as Map<String, dynamic>),
        ),
        version: $checkedConvert('version', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MeProfileToJson(MeProfile instance) => <String, dynamic>{
  'id': instance.id,
  'fullName': instance.fullName,
  'reviewerDisplayName': instance.reviewerDisplayName,
  'phone': instance.phone,
  'email': instance.email,
  'language': _$MeLanguageEnumMap[instance.language]!,
  'messageChannels': ?instance.messageChannels?.toJson(),
  'version': instance.version,
};

const _$MeLanguageEnumMap = {
  MeLanguage.tr: 'tr',
  MeLanguage.unknownDefaultOpenApi: 'unknown_default_open_api',
};

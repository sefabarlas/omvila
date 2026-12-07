// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_profile_update.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeProfileUpdateCWProxy {
  MeProfileUpdate fullName(String? fullName);

  MeProfileUpdate email(String? email);

  MeProfileUpdate language(MeLanguage? language);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeProfileUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeProfileUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  MeProfileUpdate call({String? fullName, String? email, MeLanguage? language});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeProfileUpdate.copyWith(...)` or call `instanceOfMeProfileUpdate.copyWith.fieldName(value)` for a single field.
class _$MeProfileUpdateCWProxyImpl implements _$MeProfileUpdateCWProxy {
  const _$MeProfileUpdateCWProxyImpl(this._value);

  final MeProfileUpdate _value;

  @override
  MeProfileUpdate fullName(String? fullName) => call(fullName: fullName);

  @override
  MeProfileUpdate email(String? email) => call(email: email);

  @override
  MeProfileUpdate language(MeLanguage? language) => call(language: language);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeProfileUpdate(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeProfileUpdate(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeProfileUpdate call({
    Object? fullName = const $CopyWithPlaceholder(),
    Object? email = const $CopyWithPlaceholder(),
    Object? language = const $CopyWithPlaceholder(),
  }) {
    return MeProfileUpdate(
      fullName: fullName == const $CopyWithPlaceholder()
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String?,
      email: email == const $CopyWithPlaceholder()
          ? _value.email
          // ignore: cast_nullable_to_non_nullable
          : email as String?,
      language: language == const $CopyWithPlaceholder()
          ? _value.language
          // ignore: cast_nullable_to_non_nullable
          : language as MeLanguage?,
    );
  }
}

extension $MeProfileUpdateCopyWith on MeProfileUpdate {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeProfileUpdate.copyWith(...)` or `instanceOfMeProfileUpdate.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeProfileUpdateCWProxy get copyWith => _$MeProfileUpdateCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeProfileUpdate _$MeProfileUpdateFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeProfileUpdate', json, ($checkedConvert) {
      final val = MeProfileUpdate(
        fullName: $checkedConvert('fullName', (v) => v as String?),
        email: $checkedConvert('email', (v) => v as String?),
        language: $checkedConvert(
          'language',
          (v) => $enumDecodeNullable(
            _$MeLanguageEnumMap,
            v,
            unknownValue: MeLanguage.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$MeProfileUpdateToJson(MeProfileUpdate instance) =>
    <String, dynamic>{
      'fullName': ?instance.fullName,
      'email': instance.email,
      'language': ?_$MeLanguageEnumMap[instance.language],
    };

const _$MeLanguageEnumMap = {
  MeLanguage.tr: 'tr',
  MeLanguage.unknownDefaultOpenApi: 'unknown_default_open_api',
};

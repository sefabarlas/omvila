// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_privacy_notice.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicPrivacyNoticeCWProxy {
  PublicPrivacyNotice brandName(String brandName);

  PublicPrivacyNotice version(String version);

  PublicPrivacyNotice updatedOn(DateTime updatedOn);

  PublicPrivacyNotice text(String text);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicPrivacyNotice(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicPrivacyNotice(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicPrivacyNotice call({
    String brandName,
    String version,
    DateTime updatedOn,
    String text,
  });
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfPublicPrivacyNotice.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfPublicPrivacyNotice.copyWith.fieldName(...)`
class _$PublicPrivacyNoticeCWProxyImpl implements _$PublicPrivacyNoticeCWProxy {
  const _$PublicPrivacyNoticeCWProxyImpl(this._value);

  final PublicPrivacyNotice _value;

  @override
  PublicPrivacyNotice brandName(String brandName) => this(brandName: brandName);

  @override
  PublicPrivacyNotice version(String version) => this(version: version);

  @override
  PublicPrivacyNotice updatedOn(DateTime updatedOn) =>
      this(updatedOn: updatedOn);

  @override
  PublicPrivacyNotice text(String text) => this(text: text);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `PublicPrivacyNotice(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// PublicPrivacyNotice(...).copyWith(id: 12, name: "My name")
  /// ````
  PublicPrivacyNotice call({
    Object? brandName = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
    Object? updatedOn = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
  }) {
    return PublicPrivacyNotice(
      brandName: brandName == const $CopyWithPlaceholder()
          ? _value.brandName
          // ignore: cast_nullable_to_non_nullable
          : brandName as String,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
      updatedOn: updatedOn == const $CopyWithPlaceholder()
          ? _value.updatedOn
          // ignore: cast_nullable_to_non_nullable
          : updatedOn as DateTime,
      text: text == const $CopyWithPlaceholder()
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
    );
  }
}

extension $PublicPrivacyNoticeCopyWith on PublicPrivacyNotice {
  /// Returns a callable class that can be used as follows: `instanceOfPublicPrivacyNotice.copyWith(...)` or like so:`instanceOfPublicPrivacyNotice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicPrivacyNoticeCWProxy get copyWith =>
      _$PublicPrivacyNoticeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicPrivacyNotice _$PublicPrivacyNoticeFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PublicPrivacyNotice', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['brandName', 'version', 'updatedOn', 'text'],
      );
      final val = PublicPrivacyNotice(
        brandName: $checkedConvert('brandName', (v) => v as String),
        version: $checkedConvert('version', (v) => v as String),
        updatedOn: $checkedConvert(
          'updatedOn',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        text: $checkedConvert('text', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$PublicPrivacyNoticeToJson(
  PublicPrivacyNotice instance,
) => <String, dynamic>{
  'brandName': instance.brandName,
  'version': instance.version,
  'updatedOn': const DateOnlyConverter().toJson(instance.updatedOn),
  'text': instance.text,
};

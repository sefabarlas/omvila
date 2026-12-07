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

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicPrivacyNotice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicPrivacyNotice(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicPrivacyNotice call({
    String brandName,
    String version,
    DateTime updatedOn,
    String text,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicPrivacyNotice.copyWith(...)` or call `instanceOfPublicPrivacyNotice.copyWith.fieldName(value)` for a single field.
class _$PublicPrivacyNoticeCWProxyImpl implements _$PublicPrivacyNoticeCWProxy {
  const _$PublicPrivacyNoticeCWProxyImpl(this._value);

  final PublicPrivacyNotice _value;

  @override
  PublicPrivacyNotice brandName(String brandName) => call(brandName: brandName);

  @override
  PublicPrivacyNotice version(String version) => call(version: version);

  @override
  PublicPrivacyNotice updatedOn(DateTime updatedOn) =>
      call(updatedOn: updatedOn);

  @override
  PublicPrivacyNotice text(String text) => call(text: text);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicPrivacyNotice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicPrivacyNotice(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicPrivacyNotice call({
    Object? brandName = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
    Object? updatedOn = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
  }) {
    return PublicPrivacyNotice(
      brandName: brandName == const $CopyWithPlaceholder() || brandName == null
          ? _value.brandName
          // ignore: cast_nullable_to_non_nullable
          : brandName as String,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
      updatedOn: updatedOn == const $CopyWithPlaceholder() || updatedOn == null
          ? _value.updatedOn
          // ignore: cast_nullable_to_non_nullable
          : updatedOn as DateTime,
      text: text == const $CopyWithPlaceholder() || text == null
          ? _value.text
          // ignore: cast_nullable_to_non_nullable
          : text as String,
    );
  }
}

extension $PublicPrivacyNoticeCopyWith on PublicPrivacyNotice {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicPrivacyNotice.copyWith(...)` or `instanceOfPublicPrivacyNotice.copyWith.fieldName(...)`.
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

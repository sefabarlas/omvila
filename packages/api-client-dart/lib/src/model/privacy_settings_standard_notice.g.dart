// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'privacy_settings_standard_notice.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PrivacySettingsStandardNoticeCWProxy {
  PrivacySettingsStandardNotice version(String version);

  PrivacySettingsStandardNotice updatedOn(DateTime updatedOn);

  PrivacySettingsStandardNotice text(String text);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PrivacySettingsStandardNotice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PrivacySettingsStandardNotice(...).copyWith(id: 12, name: "My name")
  /// ```
  PrivacySettingsStandardNotice call({
    String version,
    DateTime updatedOn,
    String text,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPrivacySettingsStandardNotice.copyWith(...)` or call `instanceOfPrivacySettingsStandardNotice.copyWith.fieldName(value)` for a single field.
class _$PrivacySettingsStandardNoticeCWProxyImpl
    implements _$PrivacySettingsStandardNoticeCWProxy {
  const _$PrivacySettingsStandardNoticeCWProxyImpl(this._value);

  final PrivacySettingsStandardNotice _value;

  @override
  PrivacySettingsStandardNotice version(String version) =>
      call(version: version);

  @override
  PrivacySettingsStandardNotice updatedOn(DateTime updatedOn) =>
      call(updatedOn: updatedOn);

  @override
  PrivacySettingsStandardNotice text(String text) => call(text: text);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PrivacySettingsStandardNotice(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PrivacySettingsStandardNotice(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PrivacySettingsStandardNotice call({
    Object? version = const $CopyWithPlaceholder(),
    Object? updatedOn = const $CopyWithPlaceholder(),
    Object? text = const $CopyWithPlaceholder(),
  }) {
    return PrivacySettingsStandardNotice(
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

extension $PrivacySettingsStandardNoticeCopyWith
    on PrivacySettingsStandardNotice {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPrivacySettingsStandardNotice.copyWith(...)` or `instanceOfPrivacySettingsStandardNotice.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PrivacySettingsStandardNoticeCWProxy get copyWith =>
      _$PrivacySettingsStandardNoticeCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PrivacySettingsStandardNotice _$PrivacySettingsStandardNoticeFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PrivacySettingsStandardNotice', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['version', 'updatedOn', 'text']);
  final val = PrivacySettingsStandardNotice(
    version: $checkedConvert('version', (v) => v as String),
    updatedOn: $checkedConvert(
      'updatedOn',
      (v) => const DateOnlyConverter().fromJson(v as String),
    ),
    text: $checkedConvert('text', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$PrivacySettingsStandardNoticeToJson(
  PrivacySettingsStandardNotice instance,
) => <String, dynamic>{
  'version': instance.version,
  'updatedOn': const DateOnlyConverter().toJson(instance.updatedOn),
  'text': instance.text,
};

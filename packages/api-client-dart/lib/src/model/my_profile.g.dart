// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'my_profile.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MyProfileCWProxy {
  MyProfile staffId(String staffId);

  MyProfile fullName(String fullName);

  MyProfile title(String? title);

  MyProfile photoUrl(String? photoUrl);

  MyProfile phone(String phone);

  MyProfile canEditTitle(bool canEditTitle);

  MyProfile version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MyProfile(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MyProfile(...).copyWith(id: 12, name: "My name")
  /// ```
  MyProfile call({
    String staffId,
    String fullName,
    String? title,
    String? photoUrl,
    String phone,
    bool canEditTitle,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMyProfile.copyWith(...)` or call `instanceOfMyProfile.copyWith.fieldName(value)` for a single field.
class _$MyProfileCWProxyImpl implements _$MyProfileCWProxy {
  const _$MyProfileCWProxyImpl(this._value);

  final MyProfile _value;

  @override
  MyProfile staffId(String staffId) => call(staffId: staffId);

  @override
  MyProfile fullName(String fullName) => call(fullName: fullName);

  @override
  MyProfile title(String? title) => call(title: title);

  @override
  MyProfile photoUrl(String? photoUrl) => call(photoUrl: photoUrl);

  @override
  MyProfile phone(String phone) => call(phone: phone);

  @override
  MyProfile canEditTitle(bool canEditTitle) => call(canEditTitle: canEditTitle);

  @override
  MyProfile version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MyProfile(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MyProfile(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MyProfile call({
    Object? staffId = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? title = const $CopyWithPlaceholder(),
    Object? photoUrl = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? canEditTitle = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return MyProfile(
      staffId: staffId == const $CopyWithPlaceholder() || staffId == null
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      title: title == const $CopyWithPlaceholder()
          ? _value.title
          // ignore: cast_nullable_to_non_nullable
          : title as String?,
      photoUrl: photoUrl == const $CopyWithPlaceholder()
          ? _value.photoUrl
          // ignore: cast_nullable_to_non_nullable
          : photoUrl as String?,
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      canEditTitle:
          canEditTitle == const $CopyWithPlaceholder() || canEditTitle == null
          ? _value.canEditTitle
          // ignore: cast_nullable_to_non_nullable
          : canEditTitle as bool,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $MyProfileCopyWith on MyProfile {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMyProfile.copyWith(...)` or `instanceOfMyProfile.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MyProfileCWProxy get copyWith => _$MyProfileCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MyProfile _$MyProfileFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MyProfile', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'staffId',
          'fullName',
          'phone',
          'canEditTitle',
          'version',
        ],
      );
      final val = MyProfile(
        staffId: $checkedConvert('staffId', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        title: $checkedConvert('title', (v) => v as String?),
        photoUrl: $checkedConvert('photoUrl', (v) => v as String?),
        phone: $checkedConvert('phone', (v) => v as String),
        canEditTitle: $checkedConvert('canEditTitle', (v) => v as bool),
        version: $checkedConvert('version', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MyProfileToJson(MyProfile instance) => <String, dynamic>{
  'staffId': instance.staffId,
  'fullName': instance.fullName,
  'title': ?instance.title,
  'photoUrl': ?instance.photoUrl,
  'phone': instance.phone,
  'canEditTitle': instance.canEditTitle,
  'version': instance.version,
};

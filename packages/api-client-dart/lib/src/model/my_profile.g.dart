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

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MyProfile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MyProfile(...).copyWith(id: 12, name: "My name")
  /// ````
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

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfMyProfile.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfMyProfile.copyWith.fieldName(...)`
class _$MyProfileCWProxyImpl implements _$MyProfileCWProxy {
  const _$MyProfileCWProxyImpl(this._value);

  final MyProfile _value;

  @override
  MyProfile staffId(String staffId) => this(staffId: staffId);

  @override
  MyProfile fullName(String fullName) => this(fullName: fullName);

  @override
  MyProfile title(String? title) => this(title: title);

  @override
  MyProfile photoUrl(String? photoUrl) => this(photoUrl: photoUrl);

  @override
  MyProfile phone(String phone) => this(phone: phone);

  @override
  MyProfile canEditTitle(bool canEditTitle) => this(canEditTitle: canEditTitle);

  @override
  MyProfile version(String version) => this(version: version);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `MyProfile(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// MyProfile(...).copyWith(id: 12, name: "My name")
  /// ````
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
      staffId: staffId == const $CopyWithPlaceholder()
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String,
      fullName: fullName == const $CopyWithPlaceholder()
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
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      canEditTitle: canEditTitle == const $CopyWithPlaceholder()
          ? _value.canEditTitle
          // ignore: cast_nullable_to_non_nullable
          : canEditTitle as bool,
      version: version == const $CopyWithPlaceholder()
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $MyProfileCopyWith on MyProfile {
  /// Returns a callable class that can be used as follows: `instanceOfMyProfile.copyWith(...)` or like so:`instanceOfMyProfile.copyWith.fieldName(...)`.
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

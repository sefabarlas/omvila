// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gallery_photo.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GalleryPhotoCWProxy {
  GalleryPhoto id(String id);

  GalleryPhoto url(String url);

  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GalleryPhoto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GalleryPhoto(...).copyWith(id: 12, name: "My name")
  /// ````
  GalleryPhoto call({String id, String url});
}

/// Proxy class for `copyWith` functionality. This is a callable class and can be used as follows: `instanceOfGalleryPhoto.copyWith(...)`. Additionally contains functions for specific fields e.g. `instanceOfGalleryPhoto.copyWith.fieldName(...)`
class _$GalleryPhotoCWProxyImpl implements _$GalleryPhotoCWProxy {
  const _$GalleryPhotoCWProxyImpl(this._value);

  final GalleryPhoto _value;

  @override
  GalleryPhoto id(String id) => this(id: id);

  @override
  GalleryPhoto url(String url) => this(url: url);

  @override
  /// This function **does support** nullification of nullable fields. All `null` values passed to `non-nullable` fields will be ignored. You can also use `GalleryPhoto(...).copyWith.fieldName(...)` to override fields one at a time with nullification support.
  ///
  /// Usage
  /// ```dart
  /// GalleryPhoto(...).copyWith(id: 12, name: "My name")
  /// ````
  GalleryPhoto call({
    Object? id = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
  }) {
    return GalleryPhoto(
      id: id == const $CopyWithPlaceholder()
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      url: url == const $CopyWithPlaceholder()
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String,
    );
  }
}

extension $GalleryPhotoCopyWith on GalleryPhoto {
  /// Returns a callable class that can be used as follows: `instanceOfGalleryPhoto.copyWith(...)` or like so:`instanceOfGalleryPhoto.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$GalleryPhotoCWProxy get copyWith => _$GalleryPhotoCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GalleryPhoto _$GalleryPhotoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('GalleryPhoto', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['id', 'url']);
      final val = GalleryPhoto(
        id: $checkedConvert('id', (v) => v as String),
        url: $checkedConvert('url', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$GalleryPhotoToJson(GalleryPhoto instance) =>
    <String, dynamic>{'id': instance.id, 'url': instance.url};

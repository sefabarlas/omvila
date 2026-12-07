// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'gallery_photo.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$GalleryPhotoCWProxy {
  GalleryPhoto id(String id);

  GalleryPhoto url(String url);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GalleryPhoto(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GalleryPhoto(...).copyWith(id: 12, name: "My name")
  /// ```
  GalleryPhoto call({String id, String url});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfGalleryPhoto.copyWith(...)` or call `instanceOfGalleryPhoto.copyWith.fieldName(value)` for a single field.
class _$GalleryPhotoCWProxyImpl implements _$GalleryPhotoCWProxy {
  const _$GalleryPhotoCWProxyImpl(this._value);

  final GalleryPhoto _value;

  @override
  GalleryPhoto id(String id) => call(id: id);

  @override
  GalleryPhoto url(String url) => call(url: url);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `GalleryPhoto(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// GalleryPhoto(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  GalleryPhoto call({
    Object? id = const $CopyWithPlaceholder(),
    Object? url = const $CopyWithPlaceholder(),
  }) {
    return GalleryPhoto(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      url: url == const $CopyWithPlaceholder() || url == null
          ? _value.url
          // ignore: cast_nullable_to_non_nullable
          : url as String,
    );
  }
}

extension $GalleryPhotoCopyWith on GalleryPhoto {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfGalleryPhoto.copyWith(...)` or `instanceOfGalleryPhoto.copyWith.fieldName(...)`.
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

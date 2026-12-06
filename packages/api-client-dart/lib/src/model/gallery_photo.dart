//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'gallery_photo.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GalleryPhoto {
  /// Returns a new [GalleryPhoto] instance.
  GalleryPhoto({

    required  this.id,

    required  this.url,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// Herkese açık adres (publicGetGalleryPhoto)
  @JsonKey(
    
    name: r'url',
    required: true,
    includeIfNull: false,
  )


  final String url;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GalleryPhoto &&
      other.id == id &&
      other.url == url;

    @override
    int get hashCode =>
        id.hashCode +
        url.hashCode;

  factory GalleryPhoto.fromJson(Map<String, dynamic> json) => _$GalleryPhotoFromJson(json);

  Map<String, dynamic> toJson() => _$GalleryPhotoToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


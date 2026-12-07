//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'brand_gallery_order.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BrandGalleryOrder {
  /// Returns a new [BrandGalleryOrder] instance.
  BrandGalleryOrder({

    required  this.photoIds,
  });

      /// Galerideki fotoğrafların tamamı, yeni sırasıyla
  @JsonKey(
    
    name: r'photoIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> photoIds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BrandGalleryOrder &&
      other.photoIds == photoIds;

    @override
    int get hashCode =>
        photoIds.hashCode;

  factory BrandGalleryOrder.fromJson(Map<String, dynamic> json) => _$BrandGalleryOrderFromJson(json);

  Map<String, dynamic> toJson() => _$BrandGalleryOrderToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


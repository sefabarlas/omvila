//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/admin_brand_device.dart';
import 'package:omvila_api/src/model/admin_brand_session.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_session_page.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandSessionPage {
  /// Returns a new [AdminBrandSessionPage] instance.
  AdminBrandSessionPage({

    required  this.items,

    required  this.nextCursor,

    required  this.devices,
  });

      /// Yeniden eskiye
  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<AdminBrandSession> items;



      /// Sonraki sayfa imleci
  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;



      /// Son 30 günde görülen cihazlar; her sayfada aynıdır
  @JsonKey(
    
    name: r'devices',
    required: true,
    includeIfNull: false,
  )


  final List<AdminBrandDevice> devices;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandSessionPage &&
      other.items == items &&
      other.nextCursor == nextCursor &&
      other.devices == devices;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode) +
        devices.hashCode;

  factory AdminBrandSessionPage.fromJson(Map<String, dynamic> json) => _$AdminBrandSessionPageFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandSessionPageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


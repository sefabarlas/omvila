//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/device_platform.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_device.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandDevice {
  /// Returns a new [AdminBrandDevice] instance.
  AdminBrandDevice({

    required  this.fullName,

    required  this.platform,

    required  this.appVersion,

    required  this.lastSeenUtc,
  });

      /// Kullanıcı
  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



  @JsonKey(
    
    name: r'platform',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DevicePlatform.unknownDefaultOpenApi,
  )


  final DevicePlatform platform;



      /// Son bildirilen sürüm
  @JsonKey(
    
    name: r'appVersion',
    required: true,
    includeIfNull: false,
  )


  final String appVersion;



      /// Son görülme
  @JsonKey(
    
    name: r'lastSeenUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime lastSeenUtc;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandDevice &&
      other.fullName == fullName &&
      other.platform == platform &&
      other.appVersion == appVersion &&
      other.lastSeenUtc == lastSeenUtc;

    @override
    int get hashCode =>
        fullName.hashCode +
        platform.hashCode +
        appVersion.hashCode +
        lastSeenUtc.hashCode;

  factory AdminBrandDevice.fromJson(Map<String, dynamic> json) => _$AdminBrandDeviceFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandDeviceToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


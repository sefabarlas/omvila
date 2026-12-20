//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/mobile_app.dart';
import 'package:omvila_api/src/model/device_platform.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_app_version_policy.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAppVersionPolicy {
  /// Returns a new [AdminAppVersionPolicy] instance.
  AdminAppVersionPolicy({

    required  this.app,

    required  this.platform,

    required  this.minimumVersion,

    required  this.recommendedVersion,

    required  this.devicesBelowRecommended,

     this.updatedAtUtc,

     this.updatedByName,

    required  this.version,
  });

  @JsonKey(
    
    name: r'app',
    required: true,
    includeIfNull: false,
  unknownEnumValue: MobileApp.unknownDefaultOpenApi,
  )


  final MobileApp app;



  @JsonKey(
    
    name: r'platform',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DevicePlatform.unknownDefaultOpenApi,
  )


  final DevicePlatform platform;



      /// \"En düşük sürüm\"
  @JsonKey(
    
    name: r'minimumVersion',
    required: true,
    includeIfNull: false,
  )


  final String minimumVersion;



      /// \"Önerilen sürüm\"
  @JsonKey(
    
    name: r'recommendedVersion',
    required: true,
    includeIfNull: false,
  )


  final String recommendedVersion;



      /// \"Önerilenin altında\": son deviceWindowDays günde görülen, önerilenden eski cihaz
          // minimum: 0
  @JsonKey(
    
    name: r'devicesBelowRecommended',
    required: true,
    includeIfNull: false,
  )


  final int devicesBelowRecommended;



      /// \"Son değişiklik\" anı; hiç düzenlenmediyse yok
  @JsonKey(
    
    name: r'updatedAtUtc',
    required: false,
    includeIfNull: false,
  )


  final DateTime? updatedAtUtc;



      /// \"Son değişiklik\" yapan platform kullanıcısı; hiç düzenlenmediyse yok
  @JsonKey(
    
    name: r'updatedByName',
    required: false,
    includeIfNull: false,
  )


  final String? updatedByName;



      /// Kaynak sürümü (ETag ile aynı değer)
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminAppVersionPolicy &&
      other.app == app &&
      other.platform == platform &&
      other.minimumVersion == minimumVersion &&
      other.recommendedVersion == recommendedVersion &&
      other.devicesBelowRecommended == devicesBelowRecommended &&
      other.updatedAtUtc == updatedAtUtc &&
      other.updatedByName == updatedByName &&
      other.version == version;

    @override
    int get hashCode =>
        app.hashCode +
        platform.hashCode +
        minimumVersion.hashCode +
        recommendedVersion.hashCode +
        devicesBelowRecommended.hashCode +
        updatedAtUtc.hashCode +
        updatedByName.hashCode +
        version.hashCode;

  factory AdminAppVersionPolicy.fromJson(Map<String, dynamic> json) => _$AdminAppVersionPolicyFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAppVersionPolicyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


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

part 'app_version_policy.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AppVersionPolicy {
  /// Returns a new [AppVersionPolicy] instance.
  AppVersionPolicy({

    required  this.app,

    required  this.platform,

    required  this.minimumVersion,

    required  this.recommendedVersion,

    required  this.storeUrl,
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



      /// Bundan eski sürüm açılmaz (\"Güncelleme gerekli\")
  @JsonKey(
    
    name: r'minimumVersion',
    required: true,
    includeIfNull: false,
  )


  final String minimumVersion;



      /// Bundan eski sürümde \"Yeni sürüm hazır\" şeridi; minimumVersion'dan eski olamaz
  @JsonKey(
    
    name: r'recommendedVersion',
    required: true,
    includeIfNull: false,
  )


  final String recommendedVersion;



      /// Mağaza sayfası (\"App Store'da güncelle\", \"Google Play'de güncelle\"; yapılandırmadan)
  @JsonKey(
    
    name: r'storeUrl',
    required: true,
    includeIfNull: false,
  )


  final String storeUrl;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AppVersionPolicy &&
      other.app == app &&
      other.platform == platform &&
      other.minimumVersion == minimumVersion &&
      other.recommendedVersion == recommendedVersion &&
      other.storeUrl == storeUrl;

    @override
    int get hashCode =>
        app.hashCode +
        platform.hashCode +
        minimumVersion.hashCode +
        recommendedVersion.hashCode +
        storeUrl.hashCode;

  factory AppVersionPolicy.fromJson(Map<String, dynamic> json) => _$AppVersionPolicyFromJson(json);

  Map<String, dynamic> toJson() => _$AppVersionPolicyToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


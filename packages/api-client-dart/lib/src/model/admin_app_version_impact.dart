//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_app_version_impact.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAppVersionImpact {
  /// Returns a new [AdminAppVersionImpact] instance.
  AdminAppVersionImpact({

    required  this.minimumVersion,

    required  this.devicesBelow,

    required  this.deviceWindowDays,
  });

      /// Uygulama sürümü, noktayla ayrılmış üç sayı (MAJOR.MINOR.PATCH); karşılaştırma sayısaldır
  @JsonKey(
    
    name: r'minimumVersion',
    required: true,
    includeIfNull: false,
  )


  final String minimumVersion;



      /// Son deviceWindowDays günde görülen ve minimumVersion'dan eski cihaz
          // minimum: 0
  @JsonKey(
    
    name: r'devicesBelow',
    required: true,
    includeIfNull: false,
  )


  final int devicesBelow;



      /// Pencere (gün)
          // minimum: 1
  @JsonKey(
    
    name: r'deviceWindowDays',
    required: true,
    includeIfNull: false,
  )


  final int deviceWindowDays;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminAppVersionImpact &&
      other.minimumVersion == minimumVersion &&
      other.devicesBelow == devicesBelow &&
      other.deviceWindowDays == deviceWindowDays;

    @override
    int get hashCode =>
        minimumVersion.hashCode +
        devicesBelow.hashCode +
        deviceWindowDays.hashCode;

  factory AdminAppVersionImpact.fromJson(Map<String, dynamic> json) => _$AdminAppVersionImpactFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAppVersionImpactToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


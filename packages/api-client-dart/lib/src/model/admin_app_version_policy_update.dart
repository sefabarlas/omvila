//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_app_version_policy_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminAppVersionPolicyUpdate {
  /// Returns a new [AdminAppVersionPolicyUpdate] instance.
  AdminAppVersionPolicyUpdate({

    required  this.minimumVersion,

    required  this.recommendedVersion,

    required  this.storeAvailabilityConfirmed,
  });

      /// Uygulama sürümü, noktayla ayrılmış üç sayı (MAJOR.MINOR.PATCH); karşılaştırma sayısaldır
  @JsonKey(
    
    name: r'minimumVersion',
    required: true,
    includeIfNull: false,
  )


  final String minimumVersion;



      /// Uygulama sürümü, noktayla ayrılmış üç sayı (MAJOR.MINOR.PATCH); karşılaştırma sayısaldır
  @JsonKey(
    
    name: r'recommendedVersion',
    required: true,
    includeIfNull: false,
  )


  final String recommendedVersion;



      /// \"… App Store'da herkese açık\" onayı; minimumVersion yükselirken true olmalı
  @JsonKey(
    
    name: r'storeAvailabilityConfirmed',
    required: true,
    includeIfNull: false,
  )


  final bool storeAvailabilityConfirmed;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminAppVersionPolicyUpdate &&
      other.minimumVersion == minimumVersion &&
      other.recommendedVersion == recommendedVersion &&
      other.storeAvailabilityConfirmed == storeAvailabilityConfirmed;

    @override
    int get hashCode =>
        minimumVersion.hashCode +
        recommendedVersion.hashCode +
        storeAvailabilityConfirmed.hashCode;

  factory AdminAppVersionPolicyUpdate.fromJson(Map<String, dynamic> json) => _$AdminAppVersionPolicyUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$AdminAppVersionPolicyUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


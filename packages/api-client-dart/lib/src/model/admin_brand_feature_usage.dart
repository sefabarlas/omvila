//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/admin_brand_feature.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_feature_usage.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandFeatureUsage {
  /// Returns a new [AdminBrandFeatureUsage] instance.
  AdminBrandFeatureUsage({

    required  this.feature,

    required  this.inUse,

    required  this.configured,

    required  this.count,
  });

  @JsonKey(
    
    name: r'feature',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AdminBrandFeature.unknownDefaultOpenApi,
  )


  final AdminBrandFeature feature;



      /// \"Kullanıyor\": son 30 günde en az bir kayıt
  @JsonKey(
    
    name: r'inUse',
    required: true,
    includeIfNull: false,
  )


  final bool inUse;



      /// Özellik açık; Deposit için IBAN girilmiş, LoyaltyCard için kural açık. Ayar istemeyen özellikte true
  @JsonKey(
    
    name: r'configured',
    required: true,
    includeIfNull: false,
  )


  final bool configured;



      /// Son 30 günün kaydı (BusinessApp için cihaz sayısı)
          // minimum: 0
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandFeatureUsage &&
      other.feature == feature &&
      other.inUse == inUse &&
      other.configured == configured &&
      other.count == count;

    @override
    int get hashCode =>
        feature.hashCode +
        inUse.hashCode +
        configured.hashCode +
        count.hashCode;

  factory AdminBrandFeatureUsage.fromJson(Map<String, dynamic> json) => _$AdminBrandFeatureUsageFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandFeatureUsageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


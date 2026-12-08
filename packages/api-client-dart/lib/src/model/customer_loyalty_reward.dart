//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_loyalty_reward.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerLoyaltyReward {
  /// Returns a new [CustomerLoyaltyReward] instance.
  CustomerLoyaltyReward({

    required  this.id,

    required  this.serviceId,

    required  this.serviceName,

    required  this.earnedUtc,

    required  this.expiresOn,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'serviceId',
    required: true,
    includeIfNull: false,
  )


  final String serviceId;



  @JsonKey(
    
    name: r'serviceName',
    required: true,
    includeIfNull: false,
  )


  final String serviceName;



  @JsonKey(
    
    name: r'earnedUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime earnedUtc;



      /// Son kullanım günü (bu gün dahil); süresizse null
  @JsonKey(
    
    name: r'expiresOn',
    required: true,
    includeIfNull: true,
  )
  @DateOnlyConverter()


  final DateTime? expiresOn;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerLoyaltyReward &&
      other.id == id &&
      other.serviceId == serviceId &&
      other.serviceName == serviceName &&
      other.earnedUtc == earnedUtc &&
      other.expiresOn == expiresOn;

    @override
    int get hashCode =>
        id.hashCode +
        serviceId.hashCode +
        serviceName.hashCode +
        earnedUtc.hashCode +
        (expiresOn == null ? 0 : expiresOn.hashCode);

  factory CustomerLoyaltyReward.fromJson(Map<String, dynamic> json) => _$CustomerLoyaltyRewardFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerLoyaltyRewardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


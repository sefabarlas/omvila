//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'loyalty_reward_redemption_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoyaltyRewardRedemptionRequest {
  /// Returns a new [LoyaltyRewardRedemptionRequest] instance.
  LoyaltyRewardRedemptionRequest({

    required  this.appointmentItemId,

    required  this.loyaltyRewardId,
  });

  @JsonKey(
    
    name: r'appointmentItemId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentItemId;



  @JsonKey(
    
    name: r'loyaltyRewardId',
    required: true,
    includeIfNull: false,
  )


  final String loyaltyRewardId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LoyaltyRewardRedemptionRequest &&
      other.appointmentItemId == appointmentItemId &&
      other.loyaltyRewardId == loyaltyRewardId;

    @override
    int get hashCode =>
        appointmentItemId.hashCode +
        loyaltyRewardId.hashCode;

  factory LoyaltyRewardRedemptionRequest.fromJson(Map<String, dynamic> json) => _$LoyaltyRewardRedemptionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LoyaltyRewardRedemptionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


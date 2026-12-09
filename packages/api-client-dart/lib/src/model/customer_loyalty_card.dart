//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/customer_loyalty_reward.dart';
import 'package:omvila_api/src/model/customer_loyalty_card_program.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_loyalty_card.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerLoyaltyCard {
  /// Returns a new [CustomerLoyaltyCard] instance.
  CustomerLoyaltyCard({

    required  this.program,

    required  this.stampCount,

    required  this.remainingToReward,

    required  this.rewards,
  });

  @JsonKey(
    
    name: r'program',
    required: true,
    includeIfNull: true,
  )


  final CustomerLoyaltyCardProgram? program;



          // minimum: 0
  @JsonKey(
    
    name: r'stampCount',
    required: true,
    includeIfNull: false,
  )


  final int stampCount;



      /// program null ise null
          // minimum: 1
  @JsonKey(
    
    name: r'remainingToReward',
    required: true,
    includeIfNull: true,
  )


  final int? remainingToReward;



      /// Kullanılabilir haklar, eskiden yeniye
  @JsonKey(
    
    name: r'rewards',
    required: true,
    includeIfNull: false,
  )


  final List<CustomerLoyaltyReward> rewards;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerLoyaltyCard &&
      other.program == program &&
      other.stampCount == stampCount &&
      other.remainingToReward == remainingToReward &&
      other.rewards == rewards;

    @override
    int get hashCode =>
        (program == null ? 0 : program.hashCode) +
        stampCount.hashCode +
        (remainingToReward == null ? 0 : remainingToReward.hashCode) +
        rewards.hashCode;

  factory CustomerLoyaltyCard.fromJson(Map<String, dynamic> json) => _$CustomerLoyaltyCardFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerLoyaltyCardToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


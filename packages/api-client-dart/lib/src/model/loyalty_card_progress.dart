//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/loyalty_reward_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'loyalty_card_progress.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoyaltyCardProgress {
  /// Returns a new [LoyaltyCardProgress] instance.
  LoyaltyCardProgress({

    required  this.stampCount,

    required  this.stampTarget,

    required  this.remainingToReward,

    required  this.rewardServiceName,

    required  this.rewards,
  });

          // minimum: 0
  @JsonKey(
    
    name: r'stampCount',
    required: true,
    includeIfNull: false,
  )


  final int stampCount;



          // minimum: 2
  @JsonKey(
    
    name: r'stampTarget',
    required: true,
    includeIfNull: false,
  )


  final int stampTarget;



      /// \"3 randevu sonra Fön hediye\"
          // minimum: 1
  @JsonKey(
    
    name: r'remainingToReward',
    required: true,
    includeIfNull: false,
  )


  final int remainingToReward;



      /// Kuralın şu anki hediye hizmeti
  @JsonKey(
    
    name: r'rewardServiceName',
    required: true,
    includeIfNull: false,
  )


  final String rewardServiceName;



  @JsonKey(
    
    name: r'rewards',
    required: true,
    includeIfNull: false,
  )


  final List<LoyaltyRewardSummary> rewards;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LoyaltyCardProgress &&
      other.stampCount == stampCount &&
      other.stampTarget == stampTarget &&
      other.remainingToReward == remainingToReward &&
      other.rewardServiceName == rewardServiceName &&
      other.rewards == rewards;

    @override
    int get hashCode =>
        stampCount.hashCode +
        stampTarget.hashCode +
        remainingToReward.hashCode +
        rewardServiceName.hashCode +
        rewards.hashCode;

  factory LoyaltyCardProgress.fromJson(Map<String, dynamic> json) => _$LoyaltyCardProgressFromJson(json);

  Map<String, dynamic> toJson() => _$LoyaltyCardProgressToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


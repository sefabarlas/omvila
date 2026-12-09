//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/loyalty_eligible_scope.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'loyalty_program_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoyaltyProgramUpdate {
  /// Returns a new [LoyaltyProgramUpdate] instance.
  LoyaltyProgramUpdate({

    required  this.isEnabled,

    required  this.stampTarget,

    required  this.rewardServiceId,

    required  this.eligibleScope,

    required  this.eligibleServiceIds,

    required  this.rewardValidityDays,
  });

  @JsonKey(
    
    name: r'isEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool isEnabled;



  @JsonKey(
    
    name: r'stampTarget',
    required: true,
    includeIfNull: false,
  )


  final int stampTarget;



      /// isEnabled = true iken zorunlu
  @JsonKey(
    
    name: r'rewardServiceId',
    required: true,
    includeIfNull: true,
  )


  final String? rewardServiceId;



  @JsonKey(
    
    name: r'eligibleScope',
    required: true,
    includeIfNull: false,
  unknownEnumValue: LoyaltyEligibleScope.unknownDefaultOpenApi,
  )


  final LoyaltyEligibleScope eligibleScope;



  @JsonKey(
    
    name: r'eligibleServiceIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> eligibleServiceIds;



  @JsonKey(
    
    name: r'rewardValidityDays',
    required: true,
    includeIfNull: true,
  unknownEnumValue: LoyaltyProgramUpdateRewardValidityDaysEnum.unknownDefaultOpenApi,
  )


  final LoyaltyProgramUpdateRewardValidityDaysEnum? rewardValidityDays;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LoyaltyProgramUpdate &&
      other.isEnabled == isEnabled &&
      other.stampTarget == stampTarget &&
      other.rewardServiceId == rewardServiceId &&
      other.eligibleScope == eligibleScope &&
      other.eligibleServiceIds == eligibleServiceIds &&
      other.rewardValidityDays == rewardValidityDays;

    @override
    int get hashCode =>
        isEnabled.hashCode +
        stampTarget.hashCode +
        (rewardServiceId == null ? 0 : rewardServiceId.hashCode) +
        eligibleScope.hashCode +
        eligibleServiceIds.hashCode +
        (rewardValidityDays == null ? 0 : rewardValidityDays.hashCode);

  factory LoyaltyProgramUpdate.fromJson(Map<String, dynamic> json) => _$LoyaltyProgramUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$LoyaltyProgramUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum LoyaltyProgramUpdateRewardValidityDaysEnum {
@JsonValue(90)
number90('90'),
@JsonValue(180)
number180('180'),
@JsonValue(365)
number365('365'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const LoyaltyProgramUpdateRewardValidityDaysEnum(this.value);

final String value;

@override
String toString() => value;
}



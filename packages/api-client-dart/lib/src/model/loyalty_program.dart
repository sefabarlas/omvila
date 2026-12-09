//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/loyalty_eligible_scope.dart';
import 'package:omvila_api/src/model/loyalty_program_reward_service.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'loyalty_program.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoyaltyProgram {
  /// Returns a new [LoyaltyProgram] instance.
  LoyaltyProgram({

    required  this.configured,

    required  this.isEnabled,

    required  this.stampTarget,

    required  this.stampTargetMin,

    required  this.stampTargetMax,

    required  this.rewardService,

    required  this.eligibleScope,

    required  this.eligibleServiceIds,

    required  this.rewardValidityDays,

    required  this.version,
  });

      /// Kural en az bir kez kaydedildi mi
  @JsonKey(
    
    name: r'configured',
    required: true,
    includeIfNull: false,
  )


  final bool configured;



  @JsonKey(
    
    name: r'isEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool isEnabled;



      /// \"Hedef\": kaç tamamlanan randevuda bir hediye
  @JsonKey(
    
    name: r'stampTarget',
    required: true,
    includeIfNull: false,
  )


  final int stampTarget;



  @JsonKey(
    
    name: r'stampTargetMin',
    required: true,
    includeIfNull: false,
  )


  final int stampTargetMin;



  @JsonKey(
    
    name: r'stampTargetMax',
    required: true,
    includeIfNull: false,
  )


  final int stampTargetMax;



  @JsonKey(
    
    name: r'rewardService',
    required: true,
    includeIfNull: true,
  )


  final LoyaltyProgramRewardService? rewardService;



  @JsonKey(
    
    name: r'eligibleScope',
    required: true,
    includeIfNull: false,
  unknownEnumValue: LoyaltyEligibleScope.unknownDefaultOpenApi,
  )


  final LoyaltyEligibleScope eligibleScope;



      /// SelectedServices iken damga veren hizmetler; AllServices iken boş
  @JsonKey(
    
    name: r'eligibleServiceIds',
    required: true,
    includeIfNull: false,
  )


  final List<String> eligibleServiceIds;



      /// \"Hediyenin geçerliliği\"; null = Süresiz
  @JsonKey(
    
    name: r'rewardValidityDays',
    required: true,
    includeIfNull: true,
  unknownEnumValue: LoyaltyProgramRewardValidityDaysEnum.unknownDefaultOpenApi,
  )


  final LoyaltyProgramRewardValidityDaysEnum? rewardValidityDays;



      /// Kaynak sürümü (ETag ile aynı değer)
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LoyaltyProgram &&
      other.configured == configured &&
      other.isEnabled == isEnabled &&
      other.stampTarget == stampTarget &&
      other.stampTargetMin == stampTargetMin &&
      other.stampTargetMax == stampTargetMax &&
      other.rewardService == rewardService &&
      other.eligibleScope == eligibleScope &&
      other.eligibleServiceIds == eligibleServiceIds &&
      other.rewardValidityDays == rewardValidityDays &&
      other.version == version;

    @override
    int get hashCode =>
        configured.hashCode +
        isEnabled.hashCode +
        stampTarget.hashCode +
        stampTargetMin.hashCode +
        stampTargetMax.hashCode +
        (rewardService == null ? 0 : rewardService.hashCode) +
        eligibleScope.hashCode +
        eligibleServiceIds.hashCode +
        (rewardValidityDays == null ? 0 : rewardValidityDays.hashCode) +
        version.hashCode;

  factory LoyaltyProgram.fromJson(Map<String, dynamic> json) => _$LoyaltyProgramFromJson(json);

  Map<String, dynamic> toJson() => _$LoyaltyProgramToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// \"Hediyenin geçerliliği\"; null = Süresiz
enum LoyaltyProgramRewardValidityDaysEnum {
@JsonValue(90)
number90('90'),
@JsonValue(180)
number180('180'),
@JsonValue(365)
number365('365'),
@JsonValue(11184809)
unknownDefaultOpenApi('11184809');

const LoyaltyProgramRewardValidityDaysEnum(this.value);

final String value;

@override
String toString() => value;
}



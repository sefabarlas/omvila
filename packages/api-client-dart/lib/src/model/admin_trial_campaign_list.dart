//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/admin_trial_campaign.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_trial_campaign_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminTrialCampaignList {
  /// Returns a new [AdminTrialCampaignList] instance.
  AdminTrialCampaignList({

    required  this.items,

    required  this.standardTrialDays,

    required  this.standardTrialCredits,
  });

      /// Başlangıcı en yeni olan önce
  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<AdminTrialCampaign> items;



      /// Kampanya yokken deneme süresi (gün)
          // minimum: 1
  @JsonKey(
    
    name: r'standardTrialDays',
    required: true,
    includeIfNull: false,
  )


  final int standardTrialDays;



      /// Kampanya yokken deneme hediyesi (SMS); tanımlı değilse null
          // minimum: 0
  @JsonKey(
    
    name: r'standardTrialCredits',
    required: true,
    includeIfNull: true,
  )


  final int? standardTrialCredits;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminTrialCampaignList &&
      other.items == items &&
      other.standardTrialDays == standardTrialDays &&
      other.standardTrialCredits == standardTrialCredits;

    @override
    int get hashCode =>
        items.hashCode +
        standardTrialDays.hashCode +
        (standardTrialCredits == null ? 0 : standardTrialCredits.hashCode);

  factory AdminTrialCampaignList.fromJson(Map<String, dynamic> json) => _$AdminTrialCampaignListFromJson(json);

  Map<String, dynamic> toJson() => _$AdminTrialCampaignListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


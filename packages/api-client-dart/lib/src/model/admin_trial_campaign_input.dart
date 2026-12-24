//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_trial_campaign_input.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminTrialCampaignInput {
  /// Returns a new [AdminTrialCampaignInput] instance.
  AdminTrialCampaignInput({

    required  this.name,

    required  this.startsOn,

    required  this.endsOn,

    required  this.trialDays,

    required  this.trialCredits,

    required  this.siteText,
  });

      /// Yalnız platform panelinde görünür
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// İlk kayıt günü (Europe/Istanbul, dahil)
  @JsonKey(
    
    name: r'startsOn',
    required: true,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime startsOn;



      /// Son kayıt günü (Europe/Istanbul, dahil)
  @JsonKey(
    
    name: r'endsOn',
    required: true,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime endsOn;



      /// Deneme süresi (gün)
          // minimum: 1
  @JsonKey(
    
    name: r'trialDays',
    required: true,
    includeIfNull: false,
  )


  final int trialDays;



      /// Deneme hediyesi (SMS)
          // minimum: 0
  @JsonKey(
    
    name: r'trialCredits',
    required: true,
    includeIfNull: false,
  )


  final int trialCredits;



      /// Kampanya sürerken tanıtım sitesinde görünen metin
  @JsonKey(
    
    name: r'siteText',
    required: true,
    includeIfNull: false,
  )


  final String siteText;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminTrialCampaignInput &&
      other.name == name &&
      other.startsOn == startsOn &&
      other.endsOn == endsOn &&
      other.trialDays == trialDays &&
      other.trialCredits == trialCredits &&
      other.siteText == siteText;

    @override
    int get hashCode =>
        name.hashCode +
        startsOn.hashCode +
        endsOn.hashCode +
        trialDays.hashCode +
        trialCredits.hashCode +
        siteText.hashCode;

  factory AdminTrialCampaignInput.fromJson(Map<String, dynamic> json) => _$AdminTrialCampaignInputFromJson(json);

  Map<String, dynamic> toJson() => _$AdminTrialCampaignInputToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


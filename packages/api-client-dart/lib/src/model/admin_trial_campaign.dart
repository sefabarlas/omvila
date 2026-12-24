//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/trial_campaign_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_trial_campaign.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminTrialCampaign {
  /// Returns a new [AdminTrialCampaign] instance.
  AdminTrialCampaign({

    required  this.id,

    required  this.name,

    required  this.startsOn,

    required  this.endsOn,

    required  this.trialDays,

    required  this.trialCredits,

    required  this.siteText,

    required  this.status,

    required  this.signupCount,

    required  this.version,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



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



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: TrialCampaignStatus.unknownDefaultOpenApi,
  )


  final TrialCampaignStatus status;



      /// Kampanyayla kaydolan marka sayısı
          // minimum: 0
  @JsonKey(
    
    name: r'signupCount',
    required: true,
    includeIfNull: false,
  )


  final int signupCount;



      /// Satır sürümü (If-Match)
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminTrialCampaign &&
      other.id == id &&
      other.name == name &&
      other.startsOn == startsOn &&
      other.endsOn == endsOn &&
      other.trialDays == trialDays &&
      other.trialCredits == trialCredits &&
      other.siteText == siteText &&
      other.status == status &&
      other.signupCount == signupCount &&
      other.version == version;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        startsOn.hashCode +
        endsOn.hashCode +
        trialDays.hashCode +
        trialCredits.hashCode +
        siteText.hashCode +
        status.hashCode +
        signupCount.hashCode +
        version.hashCode;

  factory AdminTrialCampaign.fromJson(Map<String, dynamic> json) => _$AdminTrialCampaignFromJson(json);

  Map<String, dynamic> toJson() => _$AdminTrialCampaignToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/public_trial_campaign.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'public_trial_offer.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicTrialOffer {
  /// Returns a new [PublicTrialOffer] instance.
  PublicTrialOffer({

    required  this.trialDays,

    required  this.trialCredits,

    required  this.campaign,
  });

      /// Deneme süresi (gün)
          // minimum: 1
  @JsonKey(
    
    name: r'trialDays',
    required: true,
    includeIfNull: false,
  )


  final int trialDays;



      /// Deneme hediyesi (SMS); yoksa null
          // minimum: 0
  @JsonKey(
    
    name: r'trialCredits',
    required: true,
    includeIfNull: true,
  )


  final int? trialCredits;



      /// Süren kampanya; yoksa null
  @JsonKey(
    
    name: r'campaign',
    required: true,
    includeIfNull: true,
  )


  final PublicTrialCampaign? campaign;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PublicTrialOffer &&
      other.trialDays == trialDays &&
      other.trialCredits == trialCredits &&
      other.campaign == campaign;

    @override
    int get hashCode =>
        trialDays.hashCode +
        (trialCredits == null ? 0 : trialCredits.hashCode) +
        (campaign == null ? 0 : campaign.hashCode);

  factory PublicTrialOffer.fromJson(Map<String, dynamic> json) => _$PublicTrialOfferFromJson(json);

  Map<String, dynamic> toJson() => _$PublicTrialOfferToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'public_trial_campaign.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicTrialCampaign {
  /// Returns a new [PublicTrialCampaign] instance.
  PublicTrialCampaign({

    required  this.siteText,

    required  this.endsOn,
  });

      /// Sitede görünen metin
  @JsonKey(
    
    name: r'siteText',
    required: true,
    includeIfNull: false,
  )


  final String siteText;



      /// Son kayıt günü (dahil)
  @JsonKey(
    
    name: r'endsOn',
    required: true,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime endsOn;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PublicTrialCampaign &&
      other.siteText == siteText &&
      other.endsOn == endsOn;

    @override
    int get hashCode =>
        siteText.hashCode +
        endsOn.hashCode;

  factory PublicTrialCampaign.fromJson(Map<String, dynamic> json) => _$PublicTrialCampaignFromJson(json);

  Map<String, dynamic> toJson() => _$PublicTrialCampaignToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


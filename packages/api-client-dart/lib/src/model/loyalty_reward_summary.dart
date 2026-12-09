//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'loyalty_reward_summary.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoyaltyRewardSummary {
  /// Returns a new [LoyaltyRewardSummary] instance.
  LoyaltyRewardSummary({

    required  this.serviceName,

    required  this.expiresOn,
  });

  @JsonKey(
    
    name: r'serviceName',
    required: true,
    includeIfNull: false,
  )


  final String serviceName;



      /// Son kullanım günü (bu gün dahil); süresizse null
  @JsonKey(
    
    name: r'expiresOn',
    required: true,
    includeIfNull: true,
  )
  @DateOnlyConverter()


  final DateTime? expiresOn;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LoyaltyRewardSummary &&
      other.serviceName == serviceName &&
      other.expiresOn == expiresOn;

    @override
    int get hashCode =>
        serviceName.hashCode +
        (expiresOn == null ? 0 : expiresOn.hashCode);

  factory LoyaltyRewardSummary.fromJson(Map<String, dynamic> json) => _$LoyaltyRewardSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$LoyaltyRewardSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


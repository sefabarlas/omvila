//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_loyalty_card_program.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerLoyaltyCardProgram {
  /// Returns a new [CustomerLoyaltyCardProgram] instance.
  CustomerLoyaltyCardProgram({

    required  this.stampTarget,

    required  this.rewardServiceName,
  });

  @JsonKey(
    
    name: r'stampTarget',
    required: true,
    includeIfNull: false,
  )


  final int stampTarget;



  @JsonKey(
    
    name: r'rewardServiceName',
    required: true,
    includeIfNull: false,
  )


  final String rewardServiceName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerLoyaltyCardProgram &&
      other.stampTarget == stampTarget &&
      other.rewardServiceName == rewardServiceName;

    @override
    int get hashCode =>
        stampTarget.hashCode +
        rewardServiceName.hashCode;

  factory CustomerLoyaltyCardProgram.fromJson(Map<String, dynamic> json) => _$CustomerLoyaltyCardProgramFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerLoyaltyCardProgramToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


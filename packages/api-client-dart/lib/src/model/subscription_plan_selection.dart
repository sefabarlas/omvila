//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/billing_cycle.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'subscription_plan_selection.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SubscriptionPlanSelection {
  /// Returns a new [SubscriptionPlanSelection] instance.
  SubscriptionPlanSelection({

    required  this.planCode,

    required  this.billingCycle,
  });

      /// Seçilen plan kodu
  @JsonKey(
    
    name: r'planCode',
    required: true,
    includeIfNull: false,
  )


  final String planCode;



  @JsonKey(
    
    name: r'billingCycle',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BillingCycle.unknownDefaultOpenApi,
  )


  final BillingCycle billingCycle;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SubscriptionPlanSelection &&
      other.planCode == planCode &&
      other.billingCycle == billingCycle;

    @override
    int get hashCode =>
        planCode.hashCode +
        billingCycle.hashCode;

  factory SubscriptionPlanSelection.fromJson(Map<String, dynamic> json) => _$SubscriptionPlanSelectionFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionPlanSelectionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


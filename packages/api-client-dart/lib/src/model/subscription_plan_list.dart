//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/subscription_plan_option.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'subscription_plan_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SubscriptionPlanList {
  /// Returns a new [SubscriptionPlanList] instance.
  SubscriptionPlanList({

    required  this.items,
  });

      /// Küçükten büyüğe
  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<SubscriptionPlanOption> items;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SubscriptionPlanList &&
      other.items == items;

    @override
    int get hashCode =>
        items.hashCode;

  factory SubscriptionPlanList.fromJson(Map<String, dynamic> json) => _$SubscriptionPlanListFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionPlanListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


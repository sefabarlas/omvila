//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/onboarding_checklist.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_onboarding.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandOnboarding {
  /// Returns a new [AdminBrandOnboarding] instance.
  AdminBrandOnboarding({

    required  this.checklist,

    required  this.canTakeBookings,
  });

  @JsonKey(
    
    name: r'checklist',
    required: true,
    includeIfNull: false,
  )


  final OnboardingChecklist checklist;



      /// Çalışma saati ve hizmet girilmiş; değilse rezervasyon sayfasından randevu alınamaz
  @JsonKey(
    
    name: r'canTakeBookings',
    required: true,
    includeIfNull: false,
  )


  final bool canTakeBookings;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandOnboarding &&
      other.checklist == checklist &&
      other.canTakeBookings == canTakeBookings;

    @override
    int get hashCode =>
        checklist.hashCode +
        canTakeBookings.hashCode;

  factory AdminBrandOnboarding.fromJson(Map<String, dynamic> json) => _$AdminBrandOnboardingFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandOnboardingToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


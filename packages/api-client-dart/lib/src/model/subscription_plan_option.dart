//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'subscription_plan_option.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class SubscriptionPlanOption {
  /// Returns a new [SubscriptionPlanOption] instance.
  SubscriptionPlanOption({

    required  this.code,

    required  this.name,

    required  this.description,

    required  this.monthlyPrice,

    required  this.yearlyPrice,

    required  this.monthlyTotal,

    required  this.yearlyTotal,

    required  this.staffLimit,

    required  this.includedBranchCount,

    required  this.extraBranchPrice,

    required  this.staffLimitExceeded,

    required  this.branchLimitExceeded,
  });

      /// Plan kodu
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



      /// Plan adı
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// \"Küçük ve orta işletmeler\"
  @JsonKey(
    
    name: r'description',
    required: true,
    includeIfNull: true,
  )


  final String? description;



      /// Aylık plan fiyatı, KDV hariç; tanımlı değilse null
  @JsonKey(
    
    name: r'monthlyPrice',
    required: true,
    includeIfNull: true,
  )


  final Money? monthlyPrice;



      /// Yıllık plan fiyatı, KDV hariç; tanımlı değilse null
  @JsonKey(
    
    name: r'yearlyPrice',
    required: true,
    includeIfNull: true,
  )


  final Money? yearlyPrice;



      /// Bir aylık dönemin ödenecek tutarı (ek şube ücreti ve KDV dahil); fiyat tanımlı değilse null
  @JsonKey(
    
    name: r'monthlyTotal',
    required: true,
    includeIfNull: true,
  )


  final Money? monthlyTotal;



      /// Bir yıllık dönemin ödenecek tutarı (ek şube ücreti ve KDV dahil); fiyat tanımlı değilse null
  @JsonKey(
    
    name: r'yearlyTotal',
    required: true,
    includeIfNull: true,
  )


  final Money? yearlyTotal;



      /// Personel sınırı; null = sınırsız
          // minimum: 0
  @JsonKey(
    
    name: r'staffLimit',
    required: true,
    includeIfNull: true,
  )


  final int? staffLimit;



      /// Dahil şube; null = sınırsız
          // minimum: 0
  @JsonKey(
    
    name: r'includedBranchCount',
    required: true,
    includeIfNull: true,
  )


  final int? includedBranchCount;



      /// Ek şube ücreti (aylık, KDV hariç); null = ek şube yok
  @JsonKey(
    
    name: r'extraBranchPrice',
    required: true,
    includeIfNull: true,
  )


  final Money? extraBranchPrice;



      /// Etkin personel sayısı bu planın sınırını aşıyor
  @JsonKey(
    
    name: r'staffLimitExceeded',
    required: true,
    includeIfNull: false,
  )


  final bool staffLimitExceeded;



      /// Etkin şube sayısı bu planın sınırını aşıyor (ek şube ücretli planda hep false)
  @JsonKey(
    
    name: r'branchLimitExceeded',
    required: true,
    includeIfNull: false,
  )


  final bool branchLimitExceeded;





    @override
    bool operator ==(Object other) => identical(this, other) || other is SubscriptionPlanOption &&
      other.code == code &&
      other.name == name &&
      other.description == description &&
      other.monthlyPrice == monthlyPrice &&
      other.yearlyPrice == yearlyPrice &&
      other.monthlyTotal == monthlyTotal &&
      other.yearlyTotal == yearlyTotal &&
      other.staffLimit == staffLimit &&
      other.includedBranchCount == includedBranchCount &&
      other.extraBranchPrice == extraBranchPrice &&
      other.staffLimitExceeded == staffLimitExceeded &&
      other.branchLimitExceeded == branchLimitExceeded;

    @override
    int get hashCode =>
        code.hashCode +
        name.hashCode +
        (description == null ? 0 : description.hashCode) +
        (monthlyPrice == null ? 0 : monthlyPrice.hashCode) +
        (yearlyPrice == null ? 0 : yearlyPrice.hashCode) +
        (monthlyTotal == null ? 0 : monthlyTotal.hashCode) +
        (yearlyTotal == null ? 0 : yearlyTotal.hashCode) +
        (staffLimit == null ? 0 : staffLimit.hashCode) +
        (includedBranchCount == null ? 0 : includedBranchCount.hashCode) +
        (extraBranchPrice == null ? 0 : extraBranchPrice.hashCode) +
        staffLimitExceeded.hashCode +
        branchLimitExceeded.hashCode;

  factory SubscriptionPlanOption.fromJson(Map<String, dynamic> json) => _$SubscriptionPlanOptionFromJson(json);

  Map<String, dynamic> toJson() => _$SubscriptionPlanOptionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


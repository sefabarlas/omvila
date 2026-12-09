//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/me_loyalty_card.dart';
import 'package:omvila_api/src/model/me_package.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'me_package_list.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class MePackageList {
  /// Returns a new [MePackageList] instance.
  MePackageList({

    required  this.activeCount,

    required  this.items,

     this.loyaltyCards,
  });

      /// \"2 aktif paket\"
          // minimum: 0
  @JsonKey(
    
    name: r'activeCount',
    required: true,
    includeIfNull: false,
  )


  final int activeCount;



      /// Önce kullanılabilirler, sonra bitenler
  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<MePackage> items;



      /// Paketlerim \"Sadakat kartı\" kartları (C6): kuralı açık olan, müşterinin kayıtlı olduğu markalar; başlıktaki \"1 sadakat kartı\" bu dizinin uzunluğudur. Paket yoksa da dolu olabilir. Alan yoksa boş kabul edilir. 
  @JsonKey(
    
    name: r'loyaltyCards',
    required: false,
    includeIfNull: false,
  )


  final List<MeLoyaltyCard>? loyaltyCards;





    @override
    bool operator ==(Object other) => identical(this, other) || other is MePackageList &&
      other.activeCount == activeCount &&
      other.items == items &&
      other.loyaltyCards == loyaltyCards;

    @override
    int get hashCode =>
        activeCount.hashCode +
        items.hashCode +
        loyaltyCards.hashCode;

  factory MePackageList.fromJson(Map<String, dynamic> json) => _$MePackageListFromJson(json);

  Map<String, dynamic> toJson() => _$MePackageListToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


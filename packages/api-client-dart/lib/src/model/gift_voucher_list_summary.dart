//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'gift_voucher_list_summary.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftVoucherListSummary {
  /// Returns a new [GiftVoucherListSummary] instance.
  GiftVoucherListSummary({

    required  this.activeCount,

    required  this.activeBalance,

    required  this.soldThisMonthCount,

    required  this.soldThisMonthAmount,

    required  this.expiringSoonCount,

    required  this.redeemedThisMonth,
  });

  @JsonKey(
    
    name: r'activeCount',
    required: true,
    includeIfNull: false,
  )


  final int activeCount;



  @JsonKey(
    
    name: r'activeBalance',
    required: true,
    includeIfNull: false,
  )


  final Money activeBalance;



  @JsonKey(
    
    name: r'soldThisMonthCount',
    required: true,
    includeIfNull: false,
  )


  final int soldThisMonthCount;



  @JsonKey(
    
    name: r'soldThisMonthAmount',
    required: true,
    includeIfNull: false,
  )


  final Money soldThisMonthAmount;



      /// GiftVoucherExpiringSoonDays içinde son günü gelen Active çek
  @JsonKey(
    
    name: r'expiringSoonCount',
    required: true,
    includeIfNull: false,
  )


  final int expiringSoonCount;



      /// Bu ay kullanılan tutar
  @JsonKey(
    
    name: r'redeemedThisMonth',
    required: true,
    includeIfNull: false,
  )


  final Money redeemedThisMonth;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftVoucherListSummary &&
      other.activeCount == activeCount &&
      other.activeBalance == activeBalance &&
      other.soldThisMonthCount == soldThisMonthCount &&
      other.soldThisMonthAmount == soldThisMonthAmount &&
      other.expiringSoonCount == expiringSoonCount &&
      other.redeemedThisMonth == redeemedThisMonth;

    @override
    int get hashCode =>
        activeCount.hashCode +
        activeBalance.hashCode +
        soldThisMonthCount.hashCode +
        soldThisMonthAmount.hashCode +
        expiringSoonCount.hashCode +
        redeemedThisMonth.hashCode;

  factory GiftVoucherListSummary.fromJson(Map<String, dynamic> json) => _$GiftVoucherListSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$GiftVoucherListSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


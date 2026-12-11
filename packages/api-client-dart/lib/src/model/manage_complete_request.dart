//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/gift_voucher_redemption_request.dart';
import 'package:omvila_api/src/model/product_line_request.dart';
import 'package:omvila_api/src/model/package_redemption_request.dart';
import 'package:omvila_api/src/model/completion_payment.dart';
import 'package:omvila_api/src/model/loyalty_reward_redemption_request.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'manage_complete_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ManageCompleteRequest {
  /// Returns a new [ManageCompleteRequest] instance.
  ManageCompleteRequest({

    required  this.payments,

     this.packageRedemptions,

     this.loyaltyRewardRedemption,

     this.giftVoucherRedemptions,

     this.productLines,

     this.productSellerStaffId,
  });

  @JsonKey(
    
    name: r'payments',
    required: true,
    includeIfNull: false,
  )


  final List<CompletionPayment> payments;



  @JsonKey(
    
    name: r'packageRedemptions',
    required: false,
    includeIfNull: false,
  )


  final List<PackageRedemptionRequest>? packageRedemptions;



      /// \"Sadakat hediyesini kullan\": bir randevuda en çok bir hak
  @JsonKey(
    
    name: r'loyaltyRewardRedemption',
    required: false,
    includeIfNull: false,
  )


  final LoyaltyRewardRedemptionRequest? loyaltyRewardRedemption;



      /// \"Hediye çeki\" ödeme satırları (C4); toplamları payments toplamıyla birlikte alınacak tutara eşit olmalı
  @JsonKey(
    
    name: r'giftVoucherRedemptions',
    required: false,
    includeIfNull: false,
  )


  final List<GiftVoucherRedemptionRequest>? giftVoucherRedemptions;



      /// \"Ürünler\" bölümü (C3); aynı ürün iki satırda olamaz
  @JsonKey(
    
    name: r'productLines',
    required: false,
    includeIfNull: false,
  )


  final List<ProductLineRequest>? productLines;



      /// \"Satan personel · ürün primi\"; verilmezse randevunun ilk kalemindeki personel
  @JsonKey(
    
    name: r'productSellerStaffId',
    required: false,
    includeIfNull: true,
  )


  final String? productSellerStaffId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ManageCompleteRequest &&
      other.payments == payments &&
      other.packageRedemptions == packageRedemptions &&
      other.loyaltyRewardRedemption == loyaltyRewardRedemption &&
      other.giftVoucherRedemptions == giftVoucherRedemptions &&
      other.productLines == productLines &&
      other.productSellerStaffId == productSellerStaffId;

    @override
    int get hashCode =>
        payments.hashCode +
        packageRedemptions.hashCode +
        (loyaltyRewardRedemption == null ? 0 : loyaltyRewardRedemption.hashCode) +
        giftVoucherRedemptions.hashCode +
        productLines.hashCode +
        (productSellerStaffId == null ? 0 : productSellerStaffId.hashCode);

  factory ManageCompleteRequest.fromJson(Map<String, dynamic> json) => _$ManageCompleteRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ManageCompleteRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


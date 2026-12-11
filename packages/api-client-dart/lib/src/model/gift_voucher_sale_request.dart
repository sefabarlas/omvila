//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/collected_payment_method.dart';
import 'package:omvila_api/src/model/money.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'gift_voucher_sale_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftVoucherSaleRequest {
  /// Returns a new [GiftVoucherSaleRequest] instance.
  GiftVoucherSaleRequest({

    required  this.branchId,

    required  this.amount,

    required  this.validityDays,

    required  this.paymentMethod,

     this.purchaserCustomerId,
  });

  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



      /// Tam lira; GiftVoucherMinAmountMinor–GiftVoucherMaxAmountMinor
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final Money amount;



      /// Geçerlilik (GiftVoucherValidityOptionsDays: 180, 365, 730)
  @JsonKey(
    
    name: r'validityDays',
    required: true,
    includeIfNull: false,
  )


  final int validityDays;



  @JsonKey(
    
    name: r'paymentMethod',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CollectedPaymentMethod.unknownDefaultOpenApi,
  )


  final CollectedPaymentMethod paymentMethod;



      /// Satın alan müşteri (isteğe bağlı)
  @JsonKey(
    
    name: r'purchaserCustomerId',
    required: false,
    includeIfNull: true,
  )


  final String? purchaserCustomerId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftVoucherSaleRequest &&
      other.branchId == branchId &&
      other.amount == amount &&
      other.validityDays == validityDays &&
      other.paymentMethod == paymentMethod &&
      other.purchaserCustomerId == purchaserCustomerId;

    @override
    int get hashCode =>
        branchId.hashCode +
        amount.hashCode +
        validityDays.hashCode +
        paymentMethod.hashCode +
        (purchaserCustomerId == null ? 0 : purchaserCustomerId.hashCode);

  factory GiftVoucherSaleRequest.fromJson(Map<String, dynamic> json) => _$GiftVoucherSaleRequestFromJson(json);

  Map<String, dynamic> toJson() => _$GiftVoucherSaleRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


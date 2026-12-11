//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/customer_ref.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'gift_voucher_redemption_view.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftVoucherRedemptionView {
  /// Returns a new [GiftVoucherRedemptionView] instance.
  GiftVoucherRedemptionView({

    required  this.id,

    required  this.appointmentId,

    required  this.branchId,

    required  this.amount,

    required  this.redeemedUtc,

     this.customer,

    required  this.serviceNames,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final Money amount;



  @JsonKey(
    
    name: r'redeemedUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime redeemedUtc;



  @JsonKey(
    
    name: r'customer',
    required: false,
    includeIfNull: false,
  )


  final CustomerRef? customer;



  @JsonKey(
    
    name: r'serviceNames',
    required: true,
    includeIfNull: false,
  )


  final List<String> serviceNames;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftVoucherRedemptionView &&
      other.id == id &&
      other.appointmentId == appointmentId &&
      other.branchId == branchId &&
      other.amount == amount &&
      other.redeemedUtc == redeemedUtc &&
      other.customer == customer &&
      other.serviceNames == serviceNames;

    @override
    int get hashCode =>
        id.hashCode +
        appointmentId.hashCode +
        branchId.hashCode +
        amount.hashCode +
        redeemedUtc.hashCode +
        customer.hashCode +
        serviceNames.hashCode;

  factory GiftVoucherRedemptionView.fromJson(Map<String, dynamic> json) => _$GiftVoucherRedemptionViewFromJson(json);

  Map<String, dynamic> toJson() => _$GiftVoucherRedemptionViewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


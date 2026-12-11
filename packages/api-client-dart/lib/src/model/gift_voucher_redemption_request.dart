//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'gift_voucher_redemption_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftVoucherRedemptionRequest {
  /// Returns a new [GiftVoucherRedemptionRequest] instance.
  GiftVoucherRedemptionRequest({

    required  this.giftVoucherId,

    required  this.amount,
  });

  @JsonKey(
    
    name: r'giftVoucherId',
    required: true,
    includeIfNull: false,
  )


  final String giftVoucherId;



      /// 0'dan büyük ve bakiyeden küçük veya eşit
  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final Money amount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftVoucherRedemptionRequest &&
      other.giftVoucherId == giftVoucherId &&
      other.amount == amount;

    @override
    int get hashCode =>
        giftVoucherId.hashCode +
        amount.hashCode;

  factory GiftVoucherRedemptionRequest.fromJson(Map<String, dynamic> json) => _$GiftVoucherRedemptionRequestFromJson(json);

  Map<String, dynamic> toJson() => _$GiftVoucherRedemptionRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


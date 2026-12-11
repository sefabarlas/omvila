//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/collected_payment_method.dart';
import 'package:omvila_api/src/model/gift_voucher_status.dart';
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/customer_ref.dart';
import 'package:omvila_api/src/model/gift_voucher_redemption_view.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'gift_voucher_detail.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftVoucherDetail {
  /// Returns a new [GiftVoucherDetail] instance.
  GiftVoucherDetail({

    required  this.id,

    required  this.code,

    required  this.displayCode,

    required  this.branchId,

    required  this.branchName,

    required  this.amount,

    required  this.balance,

    required  this.soldUtc,

    required  this.expiresOn,

     this.purchaser,

    required  this.status,

    required  this.version,

    required  this.paymentMethod,

     this.soldByName,

     this.cancelledUtc,

     this.cancelledByName,

     this.cancelReason,

    required  this.redemptions,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



      /// Kod (8 karakter, tiresiz)
  @JsonKey(
    
    name: r'code',
    required: true,
    includeIfNull: false,
  )


  final String code;



      /// Gösterim biçimi
  @JsonKey(
    
    name: r'displayCode',
    required: true,
    includeIfNull: false,
  )


  final String displayCode;



      /// Satış şubesi
  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



  @JsonKey(
    
    name: r'branchName',
    required: true,
    includeIfNull: false,
  )


  final String branchName;



  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final Money amount;



      /// \"Kalan\"
  @JsonKey(
    
    name: r'balance',
    required: true,
    includeIfNull: false,
  )


  final Money balance;



  @JsonKey(
    
    name: r'soldUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime soldUtc;



      /// Son kullanma günü (bu gün dahil), satış şubesinin yerel takvimi
  @JsonKey(
    
    name: r'expiresOn',
    required: true,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime expiresOn;



      /// Satın alan müşteri (isteğe bağlı; yalnız bilgi)
  @JsonKey(
    
    name: r'purchaser',
    required: false,
    includeIfNull: false,
  )


  final CustomerRef? purchaser;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: GiftVoucherStatus.unknownDefaultOpenApi,
  )


  final GiftVoucherStatus status;



      /// Kaynak sürümü (ETag ile aynı değer)
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;



      /// Satış tahsilatının yöntemi
  @JsonKey(
    
    name: r'paymentMethod',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CollectedPaymentMethod.unknownDefaultOpenApi,
  )


  final CollectedPaymentMethod paymentMethod;



      /// Satışı kaydeden kullanıcı
  @JsonKey(
    
    name: r'soldByName',
    required: false,
    includeIfNull: false,
  )


  final String? soldByName;



  @JsonKey(
    
    name: r'cancelledUtc',
    required: false,
    includeIfNull: false,
  )


  final DateTime? cancelledUtc;



  @JsonKey(
    
    name: r'cancelledByName',
    required: false,
    includeIfNull: false,
  )


  final String? cancelledByName;



  @JsonKey(
    
    name: r'cancelReason',
    required: false,
    includeIfNull: false,
  )


  final String? cancelReason;



  @JsonKey(
    
    name: r'redemptions',
    required: true,
    includeIfNull: false,
  )


  final List<GiftVoucherRedemptionView> redemptions;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftVoucherDetail &&
      other.id == id &&
      other.code == code &&
      other.displayCode == displayCode &&
      other.branchId == branchId &&
      other.branchName == branchName &&
      other.amount == amount &&
      other.balance == balance &&
      other.soldUtc == soldUtc &&
      other.expiresOn == expiresOn &&
      other.purchaser == purchaser &&
      other.status == status &&
      other.version == version &&
      other.paymentMethod == paymentMethod &&
      other.soldByName == soldByName &&
      other.cancelledUtc == cancelledUtc &&
      other.cancelledByName == cancelledByName &&
      other.cancelReason == cancelReason &&
      other.redemptions == redemptions;

    @override
    int get hashCode =>
        id.hashCode +
        code.hashCode +
        displayCode.hashCode +
        branchId.hashCode +
        branchName.hashCode +
        amount.hashCode +
        balance.hashCode +
        soldUtc.hashCode +
        expiresOn.hashCode +
        purchaser.hashCode +
        status.hashCode +
        version.hashCode +
        paymentMethod.hashCode +
        (soldByName == null ? 0 : soldByName.hashCode) +
        (cancelledUtc == null ? 0 : cancelledUtc.hashCode) +
        (cancelledByName == null ? 0 : cancelledByName.hashCode) +
        (cancelReason == null ? 0 : cancelReason.hashCode) +
        redemptions.hashCode;

  factory GiftVoucherDetail.fromJson(Map<String, dynamic> json) => _$GiftVoucherDetailFromJson(json);

  Map<String, dynamic> toJson() => _$GiftVoucherDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


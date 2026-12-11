//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/gift_voucher_status.dart';
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/customer_ref.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'gift_voucher_summary.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftVoucherSummary {
  /// Returns a new [GiftVoucherSummary] instance.
  GiftVoucherSummary({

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





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftVoucherSummary &&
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
      other.version == version;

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
        version.hashCode;

  factory GiftVoucherSummary.fromJson(Map<String, dynamic> json) => _$GiftVoucherSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$GiftVoucherSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/product_sale_status.dart';
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/product_sale_line_view.dart';
import 'package:omvila_api/src/model/customer_ref.dart';
import 'package:omvila_api/src/model/payment_view.dart';
import 'package:omvila_api/src/model/product_return_view.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_sale_detail.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductSaleDetail {
  /// Returns a new [ProductSaleDetail] instance.
  ProductSaleDetail({

    required  this.id,

    required  this.branchId,

     this.customer,

     this.appointmentId,

     this.sellerStaffId,

     this.sellerName,

    required  this.soldUtc,

     this.soldByName,

    required  this.total,

     this.returnedAmount,

    required  this.status,

    required  this.lines,

    required  this.payments,

    required  this.returns,

    required  this.version,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



  @JsonKey(
    
    name: r'customer',
    required: false,
    includeIfNull: false,
  )


  final CustomerRef? customer;



      /// \"Tamamla ve ödeme al\"da yazılan satışta randevu
  @JsonKey(
    
    name: r'appointmentId',
    required: false,
    includeIfNull: false,
  )


  final String? appointmentId;



  @JsonKey(
    
    name: r'sellerStaffId',
    required: false,
    includeIfNull: false,
  )


  final String? sellerStaffId;



  @JsonKey(
    
    name: r'sellerName',
    required: false,
    includeIfNull: false,
  )


  final String? sellerName;



  @JsonKey(
    
    name: r'soldUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime soldUtc;



  @JsonKey(
    
    name: r'soldByName',
    required: false,
    includeIfNull: false,
  )


  final String? soldByName;



  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final Money total;



      /// Yalnız iade varsa bulunur
  @JsonKey(
    
    name: r'returnedAmount',
    required: false,
    includeIfNull: false,
  )


  final Money? returnedAmount;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProductSaleStatus.unknownDefaultOpenApi,
  )


  final ProductSaleStatus status;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<ProductSaleLineView> lines;



      /// Satışa tahsis edilen tahsilatlar
  @JsonKey(
    
    name: r'payments',
    required: true,
    includeIfNull: false,
  )


  final List<PaymentView> payments;



  @JsonKey(
    
    name: r'returns',
    required: true,
    includeIfNull: false,
  )


  final List<ProductReturnView> returns;



      /// Kaynak sürümü (ETag ile aynı değer)
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductSaleDetail &&
      other.id == id &&
      other.branchId == branchId &&
      other.customer == customer &&
      other.appointmentId == appointmentId &&
      other.sellerStaffId == sellerStaffId &&
      other.sellerName == sellerName &&
      other.soldUtc == soldUtc &&
      other.soldByName == soldByName &&
      other.total == total &&
      other.returnedAmount == returnedAmount &&
      other.status == status &&
      other.lines == lines &&
      other.payments == payments &&
      other.returns == returns &&
      other.version == version;

    @override
    int get hashCode =>
        id.hashCode +
        branchId.hashCode +
        customer.hashCode +
        (appointmentId == null ? 0 : appointmentId.hashCode) +
        (sellerStaffId == null ? 0 : sellerStaffId.hashCode) +
        (sellerName == null ? 0 : sellerName.hashCode) +
        soldUtc.hashCode +
        (soldByName == null ? 0 : soldByName.hashCode) +
        total.hashCode +
        returnedAmount.hashCode +
        status.hashCode +
        lines.hashCode +
        payments.hashCode +
        returns.hashCode +
        version.hashCode;

  factory ProductSaleDetail.fromJson(Map<String, dynamic> json) => _$ProductSaleDetailFromJson(json);

  Map<String, dynamic> toJson() => _$ProductSaleDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


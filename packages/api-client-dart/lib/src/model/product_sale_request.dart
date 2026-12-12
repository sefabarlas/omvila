//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/product_line_request.dart';
import 'package:omvila_api/src/model/completion_payment.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_sale_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductSaleRequest {
  /// Returns a new [ProductSaleRequest] instance.
  ProductSaleRequest({

    required  this.branchId,

     this.customerId,

     this.sellerStaffId,

    required  this.lines,

    required  this.payments,
  });

  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



      /// Müşteri (isteğe bağlı)
  @JsonKey(
    
    name: r'customerId',
    required: false,
    includeIfNull: true,
  )


  final String? customerId;



      /// \"Satan personel\" (isteğe bağlı); satış primi ona yazılır
  @JsonKey(
    
    name: r'sellerStaffId',
    required: false,
    includeIfNull: true,
  )


  final String? sellerStaffId;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<ProductLineRequest> lines;



  @JsonKey(
    
    name: r'payments',
    required: true,
    includeIfNull: false,
  )


  final List<CompletionPayment> payments;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductSaleRequest &&
      other.branchId == branchId &&
      other.customerId == customerId &&
      other.sellerStaffId == sellerStaffId &&
      other.lines == lines &&
      other.payments == payments;

    @override
    int get hashCode =>
        branchId.hashCode +
        (customerId == null ? 0 : customerId.hashCode) +
        (sellerStaffId == null ? 0 : sellerStaffId.hashCode) +
        lines.hashCode +
        payments.hashCode;

  factory ProductSaleRequest.fromJson(Map<String, dynamic> json) => _$ProductSaleRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ProductSaleRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


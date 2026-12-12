//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_sale_line_view.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductSaleLineView {
  /// Returns a new [ProductSaleLineView] instance.
  ProductSaleLineView({

    required  this.id,

    required  this.productId,

    required  this.name,

    required  this.unitPrice,

    required  this.quantity,

    required  this.returnedQuantity,

    required  this.lineTotal,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'productId',
    required: true,
    includeIfNull: false,
  )


  final String productId;



      /// Satış anındaki ad
  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'unitPrice',
    required: true,
    includeIfNull: false,
  )


  final Money unitPrice;



  @JsonKey(
    
    name: r'quantity',
    required: true,
    includeIfNull: false,
  )


  final int quantity;



  @JsonKey(
    
    name: r'returnedQuantity',
    required: true,
    includeIfNull: false,
  )


  final int returnedQuantity;



  @JsonKey(
    
    name: r'lineTotal',
    required: true,
    includeIfNull: false,
  )


  final Money lineTotal;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductSaleLineView &&
      other.id == id &&
      other.productId == productId &&
      other.name == name &&
      other.unitPrice == unitPrice &&
      other.quantity == quantity &&
      other.returnedQuantity == returnedQuantity &&
      other.lineTotal == lineTotal;

    @override
    int get hashCode =>
        id.hashCode +
        productId.hashCode +
        name.hashCode +
        unitPrice.hashCode +
        quantity.hashCode +
        returnedQuantity.hashCode +
        lineTotal.hashCode;

  factory ProductSaleLineView.fromJson(Map<String, dynamic> json) => _$ProductSaleLineViewFromJson(json);

  Map<String, dynamic> toJson() => _$ProductSaleLineViewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


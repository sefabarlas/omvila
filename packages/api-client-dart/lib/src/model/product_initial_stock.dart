//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_initial_stock.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductInitialStock {
  /// Returns a new [ProductInitialStock] instance.
  ProductInitialStock({

    required  this.branchId,

    required  this.quantity,
  });

  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



      /// 0–ProductMaxMovementQuantity
          // minimum: 0
  @JsonKey(
    
    name: r'quantity',
    required: true,
    includeIfNull: false,
  )


  final int quantity;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductInitialStock &&
      other.branchId == branchId &&
      other.quantity == quantity;

    @override
    int get hashCode =>
        branchId.hashCode +
        quantity.hashCode;

  factory ProductInitialStock.fromJson(Map<String, dynamic> json) => _$ProductInitialStockFromJson(json);

  Map<String, dynamic> toJson() => _$ProductInitialStockToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/product_initial_stock.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_create_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductCreateRequest {
  /// Returns a new [ProductCreateRequest] instance.
  ProductCreateRequest({

    required  this.name,

     this.manufacturer,

     this.barcode,

    required  this.price,

     this.saleCommissionPercent,

     this.lowStockThreshold,

     this.initialStock,
  });

  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



  @JsonKey(
    
    name: r'manufacturer',
    required: false,
    includeIfNull: true,
  )


  final String? manufacturer;



  @JsonKey(
    
    name: r'barcode',
    required: false,
    includeIfNull: true,
  )


  final String? barcode;



  @JsonKey(
    
    name: r'price',
    required: true,
    includeIfNull: false,
  )


  final Money price;



          // minimum: 0
          // maximum: 100
  @JsonKey(
    
    name: r'saleCommissionPercent',
    required: false,
    includeIfNull: true,
  )


  final num? saleCommissionPercent;



      /// Verilmezse ProductDefaultLowStockThreshold
          // minimum: 0
  @JsonKey(
    
    name: r'lowStockThreshold',
    required: false,
    includeIfNull: true,
  )


  final int? lowStockThreshold;



      /// \"Başlangıç stoku\" (şube seçicideki şube)
  @JsonKey(
    
    name: r'initialStock',
    required: false,
    includeIfNull: false,
  )


  final ProductInitialStock? initialStock;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductCreateRequest &&
      other.name == name &&
      other.manufacturer == manufacturer &&
      other.barcode == barcode &&
      other.price == price &&
      other.saleCommissionPercent == saleCommissionPercent &&
      other.lowStockThreshold == lowStockThreshold &&
      other.initialStock == initialStock;

    @override
    int get hashCode =>
        name.hashCode +
        (manufacturer == null ? 0 : manufacturer.hashCode) +
        (barcode == null ? 0 : barcode.hashCode) +
        price.hashCode +
        (saleCommissionPercent == null ? 0 : saleCommissionPercent.hashCode) +
        (lowStockThreshold == null ? 0 : lowStockThreshold.hashCode) +
        (initialStock == null ? 0 : initialStock.hashCode);

  factory ProductCreateRequest.fromJson(Map<String, dynamic> json) => _$ProductCreateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ProductCreateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/product_stock_movement_view.dart';
import 'package:omvila_api/src/model/product_stock_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_detail.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductDetail {
  /// Returns a new [ProductDetail] instance.
  ProductDetail({

    required  this.id,

    required  this.name,

     this.manufacturer,

     this.barcode,

    required  this.price,

     this.saleCommissionPercent,

    required  this.lowStockThreshold,

    required  this.isActive,

    required  this.stockQuantity,

    required  this.stockStatus,

    required  this.soldThisMonthQuantity,

    required  this.version,

    required  this.branchId,

    required  this.movements,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'name',
    required: true,
    includeIfNull: false,
  )


  final String name;



      /// \"Ürün markası\" (üretici)
  @JsonKey(
    
    name: r'manufacturer',
    required: false,
    includeIfNull: false,
  )


  final String? manufacturer;



  @JsonKey(
    
    name: r'barcode',
    required: false,
    includeIfNull: false,
  )


  final String? barcode;



  @JsonKey(
    
    name: r'price',
    required: true,
    includeIfNull: false,
  )


  final Money price;



      /// Ürüne özel satış primi; null ise personelin oranı
          // minimum: 0
          // maximum: 100
  @JsonKey(
    
    name: r'saleCommissionPercent',
    required: false,
    includeIfNull: false,
  )


  final num? saleCommissionPercent;



          // minimum: 0
  @JsonKey(
    
    name: r'lowStockThreshold',
    required: true,
    includeIfNull: false,
  )


  final int lowStockThreshold;



      /// false = arşivde
  @JsonKey(
    
    name: r'isActive',
    required: true,
    includeIfNull: false,
  )


  final bool isActive;



      /// Şube stoğu (defter toplamı; eksi olabilir)
  @JsonKey(
    
    name: r'stockQuantity',
    required: true,
    includeIfNull: false,
  )


  final int stockQuantity;



  @JsonKey(
    
    name: r'stockStatus',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProductStockStatus.unknownDefaultOpenApi,
  )


  final ProductStockStatus stockStatus;



      /// Bu ay satılan adet (iadeler düşülür)
  @JsonKey(
    
    name: r'soldThisMonthQuantity',
    required: true,
    includeIfNull: false,
  )


  final int soldThisMonthQuantity;



      /// Kaynak sürümü (ETag ile aynı değer)
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;



  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



      /// Son 20 hareket, yeniden eskiye
  @JsonKey(
    
    name: r'movements',
    required: true,
    includeIfNull: false,
  )


  final List<ProductStockMovementView> movements;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductDetail &&
      other.id == id &&
      other.name == name &&
      other.manufacturer == manufacturer &&
      other.barcode == barcode &&
      other.price == price &&
      other.saleCommissionPercent == saleCommissionPercent &&
      other.lowStockThreshold == lowStockThreshold &&
      other.isActive == isActive &&
      other.stockQuantity == stockQuantity &&
      other.stockStatus == stockStatus &&
      other.soldThisMonthQuantity == soldThisMonthQuantity &&
      other.version == version &&
      other.branchId == branchId &&
      other.movements == movements;

    @override
    int get hashCode =>
        id.hashCode +
        name.hashCode +
        (manufacturer == null ? 0 : manufacturer.hashCode) +
        (barcode == null ? 0 : barcode.hashCode) +
        price.hashCode +
        (saleCommissionPercent == null ? 0 : saleCommissionPercent.hashCode) +
        lowStockThreshold.hashCode +
        isActive.hashCode +
        stockQuantity.hashCode +
        stockStatus.hashCode +
        soldThisMonthQuantity.hashCode +
        version.hashCode +
        branchId.hashCode +
        movements.hashCode;

  factory ProductDetail.fromJson(Map<String, dynamic> json) => _$ProductDetailFromJson(json);

  Map<String, dynamic> toJson() => _$ProductDetailToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


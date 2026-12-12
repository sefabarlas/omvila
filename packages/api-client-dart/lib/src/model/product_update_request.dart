//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_update_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductUpdateRequest {
  /// Returns a new [ProductUpdateRequest] instance.
  ProductUpdateRequest({

     this.name,

     this.manufacturer,

     this.barcode,

     this.price,

     this.saleCommissionPercent,

     this.lowStockThreshold,

     this.isActive,
  });

  @JsonKey(
    
    name: r'name',
    required: false,
    includeIfNull: false,
  )


  final String? name;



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
    required: false,
    includeIfNull: false,
  )


  final Money? price;



          // minimum: 0
          // maximum: 100
  @JsonKey(
    
    name: r'saleCommissionPercent',
    required: false,
    includeIfNull: true,
  )


  final num? saleCommissionPercent;



          // minimum: 0
  @JsonKey(
    
    name: r'lowStockThreshold',
    required: false,
    includeIfNull: false,
  )


  final int? lowStockThreshold;



      /// false = \"Arşivle\", true = arşivden çıkar
  @JsonKey(
    
    name: r'isActive',
    required: false,
    includeIfNull: false,
  )


  final bool? isActive;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductUpdateRequest &&
      other.name == name &&
      other.manufacturer == manufacturer &&
      other.barcode == barcode &&
      other.price == price &&
      other.saleCommissionPercent == saleCommissionPercent &&
      other.lowStockThreshold == lowStockThreshold &&
      other.isActive == isActive;

    @override
    int get hashCode =>
        name.hashCode +
        (manufacturer == null ? 0 : manufacturer.hashCode) +
        (barcode == null ? 0 : barcode.hashCode) +
        price.hashCode +
        (saleCommissionPercent == null ? 0 : saleCommissionPercent.hashCode) +
        lowStockThreshold.hashCode +
        isActive.hashCode;

  factory ProductUpdateRequest.fromJson(Map<String, dynamic> json) => _$ProductUpdateRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ProductUpdateRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


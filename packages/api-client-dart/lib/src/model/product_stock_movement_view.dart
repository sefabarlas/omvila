//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/product_stock_movement_kind.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_stock_movement_view.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductStockMovementView {
  /// Returns a new [ProductStockMovementView] instance.
  ProductStockMovementView({

    required  this.id,

    required  this.kind,

    required  this.delta,

    required  this.occurredUtc,

     this.byName,

     this.note,

     this.productSaleId,

     this.isWalkInSale,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: ProductStockMovementKind.unknownDefaultOpenApi,
  )


  final ProductStockMovementKind kind;



      /// Adet değişimi (+/−)
  @JsonKey(
    
    name: r'delta',
    required: true,
    includeIfNull: false,
  )


  final int delta;



  @JsonKey(
    
    name: r'occurredUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime occurredUtc;



      /// Kaydeden kullanıcı
  @JsonKey(
    
    name: r'byName',
    required: false,
    includeIfNull: false,
  )


  final String? byName;



  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: false,
  )


  final String? note;



      /// Sold ve Returned hareketinde satış
  @JsonKey(
    
    name: r'productSaleId',
    required: false,
    includeIfNull: false,
  )


  final String? productSaleId;



      /// Sold hareketi randevusuz satıştan (\"Satış · randevusuz\")
  @JsonKey(
    
    name: r'isWalkInSale',
    required: false,
    includeIfNull: false,
  )


  final bool? isWalkInSale;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductStockMovementView &&
      other.id == id &&
      other.kind == kind &&
      other.delta == delta &&
      other.occurredUtc == occurredUtc &&
      other.byName == byName &&
      other.note == note &&
      other.productSaleId == productSaleId &&
      other.isWalkInSale == isWalkInSale;

    @override
    int get hashCode =>
        id.hashCode +
        kind.hashCode +
        delta.hashCode +
        occurredUtc.hashCode +
        (byName == null ? 0 : byName.hashCode) +
        (note == null ? 0 : note.hashCode) +
        (productSaleId == null ? 0 : productSaleId.hashCode) +
        isWalkInSale.hashCode;

  factory ProductStockMovementView.fromJson(Map<String, dynamic> json) => _$ProductStockMovementViewFromJson(json);

  Map<String, dynamic> toJson() => _$ProductStockMovementViewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


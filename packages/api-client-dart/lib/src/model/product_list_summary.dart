//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_list_summary.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductListSummary {
  /// Returns a new [ProductListSummary] instance.
  ProductListSummary({

    required  this.activeCount,

    required  this.stockQuantity,

    required  this.soldThisMonthQuantity,

    required  this.soldThisMonthAmount,

    required  this.lowStockCount,

    required  this.outOfStockCount,

    required  this.lastCountedUtc,

     this.lastCountedByName,
  });

  @JsonKey(
    
    name: r'activeCount',
    required: true,
    includeIfNull: false,
  )


  final int activeCount;



      /// \"stokta 69 adet\" (eksi stoklar 0 sayılır)
  @JsonKey(
    
    name: r'stockQuantity',
    required: true,
    includeIfNull: false,
  )


  final int stockQuantity;



  @JsonKey(
    
    name: r'soldThisMonthQuantity',
    required: true,
    includeIfNull: false,
  )


  final int soldThisMonthQuantity;



  @JsonKey(
    
    name: r'soldThisMonthAmount',
    required: true,
    includeIfNull: false,
  )


  final Money soldThisMonthAmount;



      /// Low ve Out durumundaki ürün sayısı (\"Azalan stok\")
  @JsonKey(
    
    name: r'lowStockCount',
    required: true,
    includeIfNull: false,
  )


  final int lowStockCount;



      /// \"1 ürün tükendi\"
  @JsonKey(
    
    name: r'outOfStockCount',
    required: true,
    includeIfNull: false,
  )


  final int outOfStockCount;



      /// Son sayım (\"Son sayım\")
  @JsonKey(
    
    name: r'lastCountedUtc',
    required: true,
    includeIfNull: true,
  )


  final DateTime? lastCountedUtc;



  @JsonKey(
    
    name: r'lastCountedByName',
    required: false,
    includeIfNull: false,
  )


  final String? lastCountedByName;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductListSummary &&
      other.activeCount == activeCount &&
      other.stockQuantity == stockQuantity &&
      other.soldThisMonthQuantity == soldThisMonthQuantity &&
      other.soldThisMonthAmount == soldThisMonthAmount &&
      other.lowStockCount == lowStockCount &&
      other.outOfStockCount == outOfStockCount &&
      other.lastCountedUtc == lastCountedUtc &&
      other.lastCountedByName == lastCountedByName;

    @override
    int get hashCode =>
        activeCount.hashCode +
        stockQuantity.hashCode +
        soldThisMonthQuantity.hashCode +
        soldThisMonthAmount.hashCode +
        lowStockCount.hashCode +
        outOfStockCount.hashCode +
        (lastCountedUtc == null ? 0 : lastCountedUtc.hashCode) +
        (lastCountedByName == null ? 0 : lastCountedByName.hashCode);

  factory ProductListSummary.fromJson(Map<String, dynamic> json) => _$ProductListSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$ProductListSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


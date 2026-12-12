//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'stock_count_line_view.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StockCountLineView {
  /// Returns a new [StockCountLineView] instance.
  StockCountLineView({

    required  this.productId,

    required  this.productName,

    required  this.expectedQuantity,

    required  this.countedQuantity,

    required  this.delta,
  });

  @JsonKey(
    
    name: r'productId',
    required: true,
    includeIfNull: false,
  )


  final String productId;



  @JsonKey(
    
    name: r'productName',
    required: true,
    includeIfNull: false,
  )


  final String productName;



      /// Sayım anındaki defter stoğu
  @JsonKey(
    
    name: r'expectedQuantity',
    required: true,
    includeIfNull: false,
  )


  final int expectedQuantity;



  @JsonKey(
    
    name: r'countedQuantity',
    required: true,
    includeIfNull: false,
  )


  final int countedQuantity;



      /// Sayılan − beklenen; 0 değilse Counted hareketi yazıldı
  @JsonKey(
    
    name: r'delta',
    required: true,
    includeIfNull: false,
  )


  final int delta;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StockCountLineView &&
      other.productId == productId &&
      other.productName == productName &&
      other.expectedQuantity == expectedQuantity &&
      other.countedQuantity == countedQuantity &&
      other.delta == delta;

    @override
    int get hashCode =>
        productId.hashCode +
        productName.hashCode +
        expectedQuantity.hashCode +
        countedQuantity.hashCode +
        delta.hashCode;

  factory StockCountLineView.fromJson(Map<String, dynamic> json) => _$StockCountLineViewFromJson(json);

  Map<String, dynamic> toJson() => _$StockCountLineViewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


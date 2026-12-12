//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'stock_count_line_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StockCountLineRequest {
  /// Returns a new [StockCountLineRequest] instance.
  StockCountLineRequest({

    required  this.productId,

    required  this.countedQuantity,
  });

  @JsonKey(
    
    name: r'productId',
    required: true,
    includeIfNull: false,
  )


  final String productId;



          // minimum: 0
  @JsonKey(
    
    name: r'countedQuantity',
    required: true,
    includeIfNull: false,
  )


  final int countedQuantity;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StockCountLineRequest &&
      other.productId == productId &&
      other.countedQuantity == countedQuantity;

    @override
    int get hashCode =>
        productId.hashCode +
        countedQuantity.hashCode;

  factory StockCountLineRequest.fromJson(Map<String, dynamic> json) => _$StockCountLineRequestFromJson(json);

  Map<String, dynamic> toJson() => _$StockCountLineRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


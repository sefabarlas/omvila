//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_line_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductLineRequest {
  /// Returns a new [ProductLineRequest] instance.
  ProductLineRequest({

    required  this.productId,

    required  this.quantity,
  });

  @JsonKey(
    
    name: r'productId',
    required: true,
    includeIfNull: false,
  )


  final String productId;



      /// 1–ProductMaxLineQuantity
          // minimum: 1
  @JsonKey(
    
    name: r'quantity',
    required: true,
    includeIfNull: false,
  )


  final int quantity;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductLineRequest &&
      other.productId == productId &&
      other.quantity == quantity;

    @override
    int get hashCode =>
        productId.hashCode +
        quantity.hashCode;

  factory ProductLineRequest.fromJson(Map<String, dynamic> json) => _$ProductLineRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ProductLineRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


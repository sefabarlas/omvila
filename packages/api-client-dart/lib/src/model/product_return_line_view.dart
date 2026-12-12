//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_return_line_view.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductReturnLineView {
  /// Returns a new [ProductReturnLineView] instance.
  ProductReturnLineView({

    required  this.lineId,

    required  this.quantity,
  });

  @JsonKey(
    
    name: r'lineId',
    required: true,
    includeIfNull: false,
  )


  final String lineId;



  @JsonKey(
    
    name: r'quantity',
    required: true,
    includeIfNull: false,
  )


  final int quantity;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductReturnLineView &&
      other.lineId == lineId &&
      other.quantity == quantity;

    @override
    int get hashCode =>
        lineId.hashCode +
        quantity.hashCode;

  factory ProductReturnLineView.fromJson(Map<String, dynamic> json) => _$ProductReturnLineViewFromJson(json);

  Map<String, dynamic> toJson() => _$ProductReturnLineViewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


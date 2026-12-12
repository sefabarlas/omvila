//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/product_return_line_request.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_return_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductReturnRequest {
  /// Returns a new [ProductReturnRequest] instance.
  ProductReturnRequest({

    required  this.lines,

    required  this.restock,

    required  this.reason,
  });

  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<ProductReturnLineRequest> lines;



      /// \"Stoka geri ekle\" (varsayılan açık)
  @JsonKey(
    
    name: r'restock',
    required: true,
    includeIfNull: false,
  )


  final bool restock;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductReturnRequest &&
      other.lines == lines &&
      other.restock == restock &&
      other.reason == reason;

    @override
    int get hashCode =>
        lines.hashCode +
        restock.hashCode +
        reason.hashCode;

  factory ProductReturnRequest.fromJson(Map<String, dynamic> json) => _$ProductReturnRequestFromJson(json);

  Map<String, dynamic> toJson() => _$ProductReturnRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/product_return_line_view.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_return_view.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductReturnView {
  /// Returns a new [ProductReturnView] instance.
  ProductReturnView({

    required  this.id,

    required  this.amount,

    required  this.restock,

    required  this.reason,

     this.byName,

    required  this.returnedUtc,

    required  this.lines,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'amount',
    required: true,
    includeIfNull: false,
  )


  final Money amount;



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



  @JsonKey(
    
    name: r'byName',
    required: false,
    includeIfNull: false,
  )


  final String? byName;



  @JsonKey(
    
    name: r'returnedUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime returnedUtc;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<ProductReturnLineView> lines;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductReturnView &&
      other.id == id &&
      other.amount == amount &&
      other.restock == restock &&
      other.reason == reason &&
      other.byName == byName &&
      other.returnedUtc == returnedUtc &&
      other.lines == lines;

    @override
    int get hashCode =>
        id.hashCode +
        amount.hashCode +
        restock.hashCode +
        reason.hashCode +
        (byName == null ? 0 : byName.hashCode) +
        returnedUtc.hashCode +
        lines.hashCode;

  factory ProductReturnView.fromJson(Map<String, dynamic> json) => _$ProductReturnViewFromJson(json);

  Map<String, dynamic> toJson() => _$ProductReturnViewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


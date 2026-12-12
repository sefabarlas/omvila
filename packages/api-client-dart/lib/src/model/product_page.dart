//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/product_summary.dart';
import 'package:omvila_api/src/model/product_list_summary.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'product_page.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ProductPage {
  /// Returns a new [ProductPage] instance.
  ProductPage({

    required  this.items,

    required  this.nextCursor,

    required  this.summary,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<ProductSummary> items;



  @JsonKey(
    
    name: r'nextCursor',
    required: true,
    includeIfNull: true,
  )


  final String? nextCursor;



  @JsonKey(
    
    name: r'summary',
    required: true,
    includeIfNull: false,
  )


  final ProductListSummary summary;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ProductPage &&
      other.items == items &&
      other.nextCursor == nextCursor &&
      other.summary == summary;

    @override
    int get hashCode =>
        items.hashCode +
        (nextCursor == null ? 0 : nextCursor.hashCode) +
        summary.hashCode;

  factory ProductPage.fromJson(Map<String, dynamic> json) => _$ProductPageFromJson(json);

  Map<String, dynamic> toJson() => _$ProductPageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


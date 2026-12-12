//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/stock_count_line_view.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'stock_count_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StockCountResult {
  /// Returns a new [StockCountResult] instance.
  StockCountResult({

    required  this.id,

    required  this.branchId,

    required  this.countedUtc,

     this.countedByName,

    required  this.lines,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



  @JsonKey(
    
    name: r'countedUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime countedUtc;



  @JsonKey(
    
    name: r'countedByName',
    required: false,
    includeIfNull: false,
  )


  final String? countedByName;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<StockCountLineView> lines;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StockCountResult &&
      other.id == id &&
      other.branchId == branchId &&
      other.countedUtc == countedUtc &&
      other.countedByName == countedByName &&
      other.lines == lines;

    @override
    int get hashCode =>
        id.hashCode +
        branchId.hashCode +
        countedUtc.hashCode +
        (countedByName == null ? 0 : countedByName.hashCode) +
        lines.hashCode;

  factory StockCountResult.fromJson(Map<String, dynamic> json) => _$StockCountResultFromJson(json);

  Map<String, dynamic> toJson() => _$StockCountResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


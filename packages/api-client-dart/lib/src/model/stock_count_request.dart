//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/stock_count_line_request.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'stock_count_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StockCountRequest {
  /// Returns a new [StockCountRequest] instance.
  StockCountRequest({

    required  this.branchId,

     this.note,

    required  this.lines,
  });

  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: true,
  )


  final String? note;



  @JsonKey(
    
    name: r'lines',
    required: true,
    includeIfNull: false,
  )


  final List<StockCountLineRequest> lines;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StockCountRequest &&
      other.branchId == branchId &&
      other.note == note &&
      other.lines == lines;

    @override
    int get hashCode =>
        branchId.hashCode +
        (note == null ? 0 : note.hashCode) +
        lines.hashCode;

  factory StockCountRequest.fromJson(Map<String, dynamic> json) => _$StockCountRequestFromJson(json);

  Map<String, dynamic> toJson() => _$StockCountRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


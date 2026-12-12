//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'stock_movement_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StockMovementRequest {
  /// Returns a new [StockMovementRequest] instance.
  StockMovementRequest({

    required  this.branchId,

    required  this.kind,

    required  this.quantity,

     this.note,
  });

  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: StockMovementRequestKindEnum.unknownDefaultOpenApi,
  )


  final StockMovementRequestKindEnum kind;



      /// 1–ProductMaxMovementQuantity
          // minimum: 1
  @JsonKey(
    
    name: r'quantity',
    required: true,
    includeIfNull: false,
  )


  final int quantity;



  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: true,
  )


  final String? note;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StockMovementRequest &&
      other.branchId == branchId &&
      other.kind == kind &&
      other.quantity == quantity &&
      other.note == note;

    @override
    int get hashCode =>
        branchId.hashCode +
        kind.hashCode +
        quantity.hashCode +
        (note == null ? 0 : note.hashCode);

  factory StockMovementRequest.fromJson(Map<String, dynamic> json) => _$StockMovementRequestFromJson(json);

  Map<String, dynamic> toJson() => _$StockMovementRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum StockMovementRequestKindEnum {
@JsonValue(r'Received')
received(r'Received'),
@JsonValue(r'Consumed')
consumed(r'Consumed'),
@JsonValue(r'Damaged')
damaged(r'Damaged'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const StockMovementRequestKindEnum(this.value);

final String value;

@override
String toString() => value;
}



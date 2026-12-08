//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'loyalty_adjustment_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class LoyaltyAdjustmentRequest {
  /// Returns a new [LoyaltyAdjustmentRequest] instance.
  LoyaltyAdjustmentRequest({

    required  this.direction,

    required  this.count,

    required  this.reason,
  });

      /// \"Damga ekle\" / \"Damga geri al\"
  @JsonKey(
    
    name: r'direction',
    required: true,
    includeIfNull: false,
  unknownEnumValue: LoyaltyAdjustmentRequestDirectionEnum.unknownDefaultOpenApi,
  )


  final LoyaltyAdjustmentRequestDirectionEnum direction;



          // minimum: 1
          // maximum: 50
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;



  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is LoyaltyAdjustmentRequest &&
      other.direction == direction &&
      other.count == count &&
      other.reason == reason;

    @override
    int get hashCode =>
        direction.hashCode +
        count.hashCode +
        reason.hashCode;

  factory LoyaltyAdjustmentRequest.fromJson(Map<String, dynamic> json) => _$LoyaltyAdjustmentRequestFromJson(json);

  Map<String, dynamic> toJson() => _$LoyaltyAdjustmentRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// \"Damga ekle\" / \"Damga geri al\"
enum LoyaltyAdjustmentRequestDirectionEnum {
@JsonValue(r'Add')
add(r'Add'),
@JsonValue(r'Remove')
remove(r'Remove'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const LoyaltyAdjustmentRequestDirectionEnum(this.value);

final String value;

@override
String toString() => value;
}



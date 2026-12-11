//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'gift_voucher_cancel_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class GiftVoucherCancelRequest {
  /// Returns a new [GiftVoucherCancelRequest] instance.
  GiftVoucherCancelRequest({

    required  this.reason,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is GiftVoucherCancelRequest &&
      other.reason == reason;

    @override
    int get hashCode =>
        reason.hashCode;

  factory GiftVoucherCancelRequest.fromJson(Map<String, dynamic> json) => _$GiftVoucherCancelRequestFromJson(json);

  Map<String, dynamic> toJson() => _$GiftVoucherCancelRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/customer_sms_template.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_sms_send_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerSmsSendRequest {
  /// Returns a new [CustomerSmsSendRequest] instance.
  CustomerSmsSendRequest({

    required  this.template,

     this.appointmentId,
  });

  @JsonKey(
    
    name: r'template',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerSmsTemplate.unknownDefaultOpenApi,
  )


  final CustomerSmsTemplate template;



      /// Randevu; verilmezse sunucu şablona uygun en yakın randevuyu seçer
  @JsonKey(
    
    name: r'appointmentId',
    required: false,
    includeIfNull: false,
  )


  final String? appointmentId;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerSmsSendRequest &&
      other.template == template &&
      other.appointmentId == appointmentId;

    @override
    int get hashCode =>
        template.hashCode +
        appointmentId.hashCode;

  factory CustomerSmsSendRequest.fromJson(Map<String, dynamic> json) => _$CustomerSmsSendRequestFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerSmsSendRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


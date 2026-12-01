//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/customer_sms_template.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_sms_send_result.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerSmsSendResult {
  /// Returns a new [CustomerSmsSendResult] instance.
  CustomerSmsSendResult({

    required  this.template,

    required  this.appointmentId,

     this.deferredUntilUtc,
  });

  @JsonKey(
    
    name: r'template',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerSmsTemplate.unknownDefaultOpenApi,
  )


  final CustomerSmsTemplate template;



      /// Mesajın ait olduğu randevu
  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



      /// Sessiz saat nedeniyle gönderileceği an (yoksa hemen gider)
  @JsonKey(
    
    name: r'deferredUntilUtc',
    required: false,
    includeIfNull: false,
  )


  final DateTime? deferredUntilUtc;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerSmsSendResult &&
      other.template == template &&
      other.appointmentId == appointmentId &&
      other.deferredUntilUtc == deferredUntilUtc;

    @override
    int get hashCode =>
        template.hashCode +
        appointmentId.hashCode +
        deferredUntilUtc.hashCode;

  factory CustomerSmsSendResult.fromJson(Map<String, dynamic> json) => _$CustomerSmsSendResultFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerSmsSendResultToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/message_channel.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'public_otp_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicOtpRequest {
  /// Returns a new [PublicOtpRequest] instance.
  PublicOtpRequest({

    required  this.phone,

    required  this.branchId,

     this.channel,
  });

      /// Serbest biçimli telefon girişi; sunucu E.164'e çevirir (\"0532 418 77 05\", \"5324187705\", \"+90 532 418 7705\")
  @JsonKey(
    
    name: r'phone',
    required: true,
    includeIfNull: false,
  )


  final String phone;



  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



      /// Bilgileriniz ekranında seçilen kanal (H-07 K3, \"SMS ile al\"). Sms ve SMS açıksa kod WhatsApp denenmeden SMS'ten gider ve yanıtın challenge.channel değeri Sms olur. Yoksa veya WhatsApp ise bugünkü sıra (WhatsApp, ulaşmazsa SMS). Tercih burada kaydedilmez; kayıt randevu oluşurken (PublicAppointmentCreate.messageChannel) yazılır 
  @JsonKey(
    
    name: r'channel',
    required: false,
    includeIfNull: false,
  unknownEnumValue: MessageChannel.unknownDefaultOpenApi,
  )


  final MessageChannel? channel;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PublicOtpRequest &&
      other.phone == phone &&
      other.branchId == branchId &&
      other.channel == channel;

    @override
    int get hashCode =>
        phone.hashCode +
        branchId.hashCode +
        channel.hashCode;

  factory PublicOtpRequest.fromJson(Map<String, dynamic> json) => _$PublicOtpRequestFromJson(json);

  Map<String, dynamic> toJson() => _$PublicOtpRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


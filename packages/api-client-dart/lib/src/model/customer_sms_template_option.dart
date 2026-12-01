//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/customer_sms_unavailable_reason.dart';
import 'package:omvila_api/src/model/customer_sms_template.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_sms_template_option.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerSmsTemplateOption {
  /// Returns a new [CustomerSmsTemplateOption] instance.
  CustomerSmsTemplateOption({

    required  this.template,

    required  this.available,

     this.unavailableReason,

     this.appointmentId,

     this.appointmentStartUtc,

     this.timeZone,

     this.previewText,

     this.credits,

     this.deferredUntilUtc,
  });

  @JsonKey(
    
    name: r'template',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerSmsTemplate.unknownDefaultOpenApi,
  )


  final CustomerSmsTemplate template;



      /// Seçilebilir mi
  @JsonKey(
    
    name: r'available',
    required: true,
    includeIfNull: false,
  )


  final bool available;



  @JsonKey(
    
    name: r'unavailableReason',
    required: false,
    includeIfNull: false,
  unknownEnumValue: CustomerSmsUnavailableReason.unknownDefaultOpenApi,
  )


  final CustomerSmsUnavailableReason? unavailableReason;



      /// Mesajın ait olduğu randevu (uygunsa)
  @JsonKey(
    
    name: r'appointmentId',
    required: false,
    includeIfNull: false,
  )


  final String? appointmentId;



      /// Randevunun başlangıcı (uygunsa)
  @JsonKey(
    
    name: r'appointmentStartUtc',
    required: false,
    includeIfNull: false,
  )


  final DateTime? appointmentStartUtc;



      /// IANA saat dilimi
  @JsonKey(
    
    name: r'timeZone',
    required: false,
    includeIfNull: false,
  )


  final String? timeZone;



      /// Gidecek metnin önizlemesi (uygunsa; kapora metninde IBAN maskeli)
  @JsonKey(
    
    name: r'previewText',
    required: false,
    includeIfNull: false,
  )


  final String? previewText;



      /// Harcanacak kontör (parça sayısı; uygunsa)
          // minimum: 1
  @JsonKey(
    
    name: r'credits',
    required: false,
    includeIfNull: false,
  )


  final int? credits;



      /// Şimdi gönderilirse sessiz saat nedeniyle kaydırılacağı an (yalnız hatırlatma ve bağlantıda)
  @JsonKey(
    
    name: r'deferredUntilUtc',
    required: false,
    includeIfNull: false,
  )


  final DateTime? deferredUntilUtc;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerSmsTemplateOption &&
      other.template == template &&
      other.available == available &&
      other.unavailableReason == unavailableReason &&
      other.appointmentId == appointmentId &&
      other.appointmentStartUtc == appointmentStartUtc &&
      other.timeZone == timeZone &&
      other.previewText == previewText &&
      other.credits == credits &&
      other.deferredUntilUtc == deferredUntilUtc;

    @override
    int get hashCode =>
        template.hashCode +
        available.hashCode +
        unavailableReason.hashCode +
        appointmentId.hashCode +
        appointmentStartUtc.hashCode +
        timeZone.hashCode +
        previewText.hashCode +
        credits.hashCode +
        deferredUntilUtc.hashCode;

  factory CustomerSmsTemplateOption.fromJson(Map<String, dynamic> json) => _$CustomerSmsTemplateOptionFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerSmsTemplateOptionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


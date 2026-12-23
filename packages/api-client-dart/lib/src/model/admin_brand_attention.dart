//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/admin_brand_attention_reason.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_attention.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandAttention {
  /// Returns a new [AdminBrandAttention] instance.
  AdminBrandAttention({

    required  this.reason,

     this.days,

     this.missingSteps,

     this.hasAppointments,

     this.recentAppointmentCount,

     this.weeklyAppointmentAverage,

     this.failedMessageCount,

     this.attemptedMessageCount,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AdminBrandAttentionReason.unknownDefaultOpenApi,
  )


  final AdminBrandAttentionReason reason;



      /// PastDue gecikme, TrialEnding kalan, StalledOnboarding kayıttan beri, Inactive son etkinlikten beri geçen gün (30 günden eskiyse dönmez)
          // minimum: 0
  @JsonKey(
    
    name: r'days',
    required: false,
    includeIfNull: false,
  )


  final int? days;



      /// StalledOnboarding: randevu almayı engelleyen eksik adımlar
  @JsonKey(
    
    name: r'missingSteps',
    required: false,
    includeIfNull: false,
  unknownEnumValue: AdminBrandAttentionMissingStepsEnum.unknownDefaultOpenApi,
  )


  final List<AdminBrandAttentionMissingStepsEnum>? missingSteps;



      /// TrialEnding: marka hiç randevu aldı mı
  @JsonKey(
    
    name: r'hasAppointments',
    required: false,
    includeIfNull: false,
  )


  final bool? hasAppointments;



      /// AppointmentDrop: son 7 günün randevusu
          // minimum: 0
  @JsonKey(
    
    name: r'recentAppointmentCount',
    required: false,
    includeIfNull: false,
  )


  final int? recentAppointmentCount;



      /// AppointmentDrop: önceki 4 haftanın haftalık ortalaması
          // minimum: 0
  @JsonKey(
    
    name: r'weeklyAppointmentAverage',
    required: false,
    includeIfNull: false,
  )


  final num? weeklyAppointmentAverage;



      /// MessagesFailing: son 7 günün iletilemeyen mesajı (kontör yetersizliği hariç)
          // minimum: 0
  @JsonKey(
    
    name: r'failedMessageCount',
    required: false,
    includeIfNull: false,
  )


  final int? failedMessageCount;



      /// MessagesFailing: son 7 günde denenen mesaj
          // minimum: 0
  @JsonKey(
    
    name: r'attemptedMessageCount',
    required: false,
    includeIfNull: false,
  )


  final int? attemptedMessageCount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandAttention &&
      other.reason == reason &&
      other.days == days &&
      other.missingSteps == missingSteps &&
      other.hasAppointments == hasAppointments &&
      other.recentAppointmentCount == recentAppointmentCount &&
      other.weeklyAppointmentAverage == weeklyAppointmentAverage &&
      other.failedMessageCount == failedMessageCount &&
      other.attemptedMessageCount == attemptedMessageCount;

    @override
    int get hashCode =>
        reason.hashCode +
        days.hashCode +
        missingSteps.hashCode +
        hasAppointments.hashCode +
        recentAppointmentCount.hashCode +
        weeklyAppointmentAverage.hashCode +
        failedMessageCount.hashCode +
        attemptedMessageCount.hashCode;

  factory AdminBrandAttention.fromJson(Map<String, dynamic> json) => _$AdminBrandAttentionFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandAttentionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum AdminBrandAttentionMissingStepsEnum {
@JsonValue(r'WorkingHours')
workingHours(r'WorkingHours'),
@JsonValue(r'Services')
services(r'Services'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AdminBrandAttentionMissingStepsEnum(this.value);

final String value;

@override
String toString() => value;
}



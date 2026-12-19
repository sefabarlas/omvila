//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/notification_template_setting.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'notification_settings.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class NotificationSettings {
  /// Returns a new [NotificationSettings] instance.
  NotificationSettings({

    required  this.reminderOffsetsMinutes,

    required  this.reviewInviteEnabled,

    required  this.weeklySummaryEmailEnabled,

    required  this.whatsAppEnabled,

    required  this.templates,

    required  this.version,
  });

      /// \"Randevu hatırlatma zamanları\" (dakika, randevudan önce); boş dizi = hatırlatma yok. 1440 = \"1 gün önce\", 120 = \"2 saat önce\"
  @JsonKey(
    
    name: r'reminderOffsetsMinutes',
    required: true,
    includeIfNull: false,
  )


  final Set<int> reminderOffsetsMinutes;



      /// \"Değerlendirme daveti\" (randevu tamamlandıktan sonra)
  @JsonKey(
    
    name: r'reviewInviteEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool reviewInviteEnabled;



      /// \"Haftalık özet e-postası\": her pazartesi geçen haftanın özeti işletmenin e-postasına gider (owner.weekly_summary). Varsayılan açık. Diğer işletme e-postaları (abonelik, havale, kontör) kapatılamaz. 
  @JsonKey(
    
    name: r'weeklySummaryEmailEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool weeklySummaryEmailEnabled;



      /// \"Müşteri mesajlarını WhatsApp ile gönder\" (H-07 K3). Varsayılan açık. Kapalıysa ve SMS açıksa markanın müşteriye giden bütün mesajları (rezervasyon doğrulama kodu dahil) WhatsApp denenmeden SMS ile gider. Panel anahtarı yalnız platformda WhatsApp ve SMS ikisi de açıkken gösterir (ManageSession.messageChannels platform değerini değil markanın etkin değerini taşıdığından ayarın kendisi buradan okunur) 
  @JsonKey(
    
    name: r'whatsAppEnabled',
    required: true,
    includeIfNull: false,
  )


  final bool whatsAppEnabled;



      /// Salonun ezebildiği SMS şablonları
  @JsonKey(
    
    name: r'templates',
    required: true,
    includeIfNull: false,
  )


  final List<NotificationTemplateSetting> templates;



      /// Kaynak sürümü (ETag ile aynı değer)
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is NotificationSettings &&
      other.reminderOffsetsMinutes == reminderOffsetsMinutes &&
      other.reviewInviteEnabled == reviewInviteEnabled &&
      other.weeklySummaryEmailEnabled == weeklySummaryEmailEnabled &&
      other.whatsAppEnabled == whatsAppEnabled &&
      other.templates == templates &&
      other.version == version;

    @override
    int get hashCode =>
        reminderOffsetsMinutes.hashCode +
        reviewInviteEnabled.hashCode +
        weeklySummaryEmailEnabled.hashCode +
        whatsAppEnabled.hashCode +
        templates.hashCode +
        version.hashCode;

  factory NotificationSettings.fromJson(Map<String, dynamic> json) => _$NotificationSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$NotificationSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


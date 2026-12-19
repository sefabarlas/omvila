//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/message_channel.dart';
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/customer_last_notification.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_summary.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerSummary {
  /// Returns a new [CustomerSummary] instance.
  CustomerSummary({

    required  this.id,

    required  this.fullName,

     this.phone,

     this.phoneMasked,

     this.birthYear,

    required  this.visitCount,

    required  this.noShowCount,

     this.lastVisitOn,

     this.lastVisitNoShowOn,

     this.nextAppointmentUtc,

     this.totalSpent,

     this.isNew,

     this.isNoShowRisk,

    required  this.tags,

     this.notes,

     this.messageChannel,

     this.lastNotification,
  });

      /// BrandCustomer kimliği
  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



      /// E.164 telefon
  @JsonKey(
    
    name: r'phone',
    required: false,
    includeIfNull: false,
  )


  final String? phone;



  @JsonKey(
    
    name: r'phoneMasked',
    required: false,
    includeIfNull: false,
  )


  final String? phoneMasked;



  @JsonKey(
    
    name: r'birthYear',
    required: false,
    includeIfNull: false,
  )


  final int? birthYear;



  @JsonKey(
    
    name: r'visitCount',
    required: true,
    includeIfNull: false,
  )


  final int visitCount;



  @JsonKey(
    
    name: r'noShowCount',
    required: true,
    includeIfNull: false,
  )


  final int noShowCount;



      /// Son tamamlanan ziyaretin günü
  @JsonKey(
    
    name: r'lastVisitOn',
    required: false,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime? lastVisitOn;



      /// Son sonuçlanan randevu (Tamamlandı veya Gelmedi, başlangıca göre en yenisi) gelmedi ise o randevunun günü (markanın saat diliminde); değilse null. Doluysa listede son ziyaret bu günle ve \"(gelmedi)\" ekiyle gösterilir (\"Bugün (gelmedi)\"). 
  @JsonKey(
    
    name: r'lastVisitNoShowOn',
    required: false,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime? lastVisitNoShowOn;



  @JsonKey(
    
    name: r'nextAppointmentUtc',
    required: false,
    includeIfNull: false,
  )


  final DateTime? nextAppointmentUtc;



  @JsonKey(
    
    name: r'totalSpent',
    required: false,
    includeIfNull: false,
  )


  final Money? totalSpent;



  @JsonKey(
    
    name: r'isNew',
    required: false,
    includeIfNull: false,
  )


  final bool? isNew;



  @JsonKey(
    
    name: r'isNoShowRisk',
    required: false,
    includeIfNull: false,
  )


  final bool? isNoShowRisk;



      /// Hesaplanan sistem etiketleri (saklanmaz; alan-modeli.md § Tag): \"Düzenli\", \"Yeni\", \"Paketli\" (Active ve kalan seansı olan en az bir paket), \"N kez gelmedi\" (gelmeme riski). 
  @JsonKey(
    
    name: r'tags',
    required: true,
    includeIfNull: false,
  )


  final List<String> tags;



  @JsonKey(
    
    name: r'notes',
    required: false,
    includeIfNull: false,
  )


  final String? notes;



      /// \"Mesaj tercihi · SMS · müşteri seçti\" (H-07 K3): müşterinin bu markada seçtiği randevu mesajı kanalı; yalnız müşteri kartında (manageGetCustomer) döner, müşteri hiç seçmediyse null (satır gösterilmez). Salon değiştiremez 
  @JsonKey(
    
    name: r'messageChannel',
    required: false,
    includeIfNull: false,
  unknownEnumValue: MessageChannel.unknownDefaultOpenApi,
  )


  final MessageChannel? messageChannel;



      /// \"Son bildirim · WhatsApp · teslim edildi\": müşteriye giden son bildirim; yalnız müşteri kartında (manageGetCustomer) döner, hiç gitmediyse null
  @JsonKey(
    
    name: r'lastNotification',
    required: false,
    includeIfNull: false,
  )


  final CustomerLastNotification? lastNotification;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerSummary &&
      other.id == id &&
      other.fullName == fullName &&
      other.phone == phone &&
      other.phoneMasked == phoneMasked &&
      other.birthYear == birthYear &&
      other.visitCount == visitCount &&
      other.noShowCount == noShowCount &&
      other.lastVisitOn == lastVisitOn &&
      other.lastVisitNoShowOn == lastVisitNoShowOn &&
      other.nextAppointmentUtc == nextAppointmentUtc &&
      other.totalSpent == totalSpent &&
      other.isNew == isNew &&
      other.isNoShowRisk == isNoShowRisk &&
      other.tags == tags &&
      other.notes == notes &&
      other.messageChannel == messageChannel &&
      other.lastNotification == lastNotification;

    @override
    int get hashCode =>
        id.hashCode +
        fullName.hashCode +
        phone.hashCode +
        phoneMasked.hashCode +
        (birthYear == null ? 0 : birthYear.hashCode) +
        visitCount.hashCode +
        noShowCount.hashCode +
        (lastVisitOn == null ? 0 : lastVisitOn.hashCode) +
        (lastVisitNoShowOn == null ? 0 : lastVisitNoShowOn.hashCode) +
        (nextAppointmentUtc == null ? 0 : nextAppointmentUtc.hashCode) +
        totalSpent.hashCode +
        isNew.hashCode +
        isNoShowRisk.hashCode +
        tags.hashCode +
        (notes == null ? 0 : notes.hashCode) +
        (messageChannel == null ? 0 : messageChannel.hashCode) +
        (lastNotification == null ? 0 : lastNotification.hashCode);

  factory CustomerSummary.fromJson(Map<String, dynamic> json) => _$CustomerSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


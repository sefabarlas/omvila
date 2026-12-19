//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/message_channel.dart';
import 'package:omvila_api/src/model/appointment_item_request.dart';
import 'package:omvila_api/src/model/public_appointment_create_use_package_items_inner.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'public_appointment_create.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PublicAppointmentCreate {
  /// Returns a new [PublicAppointmentCreate] instance.
  PublicAppointmentCreate({

    required  this.items,

     this.sameStaffForAll = true,

    required  this.startUtc,

    required  this.fullName,

     this.customerNote,

     this.usePackageItems,

    required  this.privacyNoticeAcknowledged,

    required  this.privacyNoticeVersion,

     this.marketingConsent = false,

     this.messageChannel,
  });

  @JsonKey(
    
    name: r'items',
    required: true,
    includeIfNull: false,
  )


  final List<AppointmentItemRequest> items;



  @JsonKey(
    defaultValue: true,
    name: r'sameStaffForAll',
    required: false,
    includeIfNull: false,
  )


  final bool? sameStaffForAll;



  @JsonKey(
    
    name: r'startUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime startUtc;



  @JsonKey(
    
    name: r'fullName',
    required: true,
    includeIfNull: false,
  )


  final String fullName;



      /// \"Salona notunuz\"
  @JsonKey(
    
    name: r'customerNote',
    required: false,
    includeIfNull: true,
  )


  final String? customerNote;



      /// Paketten düşülecek kalemler (\"Fön paketinizden düşülsün\"; seçenekler publicListMyPackages'tan). Seans randevu oluşurken ayrılır, randevu iptal olursa geri döner, gelmedi olursa dönmez. Paketten düşülen kalem kapora ve \"Salonda ödenecek\" tutarına girmez. Paket kalemi bu müşterinin değilse, Active değilse, süresi geçmişse, kalan seansı yoksa, hizmet uyuşmuyorsa veya şubede kullanılamıyorsa 409 package_session_unavailable 
  @JsonKey(
    
    name: r'usePackageItems',
    required: false,
    includeIfNull: false,
  )


  final List<PublicAppointmentCreateUsePackageItemsInner>? usePackageItems;



      /// Aydınlatma metni okundu
  @JsonKey(
    
    name: r'privacyNoticeAcknowledged',
    required: true,
    includeIfNull: false,
  )


  final bool privacyNoticeAcknowledged;



  @JsonKey(
    
    name: r'privacyNoticeVersion',
    required: true,
    includeIfNull: false,
  )


  final String privacyNoticeVersion;



      /// Salonun kampanyalarından SMS ve e-posta (isteğe bağlı)
  @JsonKey(
    defaultValue: false,
    name: r'marketingConsent',
    required: false,
    includeIfNull: false,
  )


  final bool? marketingConsent;



      /// Randevu mesajlarının kanalı (H-07 K3; rezervasyon Bilgileriniz ve uygulama Son kontrol, \"SMS ile al\"). Gönderilirse o marka için WhatsAppMessages kanal tercihi (ConsentRecord; WhatsApp = verildi, Sms = verilmedi) privacyNoticeVersion ile yazılır; değer son kayıtla aynıysa satır yazılmaz. Gönderilmezse kayıt değişmez. Kanal tercihi açık rıza değildir, kampanya onayından ayrıdır. SMS kapalıyken Sms yok sayılır (WhatsApp tek kanal). Tercih Sms ise bu markanın müşteriye giden mesajlarında WhatsApp denenmez 
  @JsonKey(
    
    name: r'messageChannel',
    required: false,
    includeIfNull: false,
  unknownEnumValue: MessageChannel.unknownDefaultOpenApi,
  )


  final MessageChannel? messageChannel;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PublicAppointmentCreate &&
      other.items == items &&
      other.sameStaffForAll == sameStaffForAll &&
      other.startUtc == startUtc &&
      other.fullName == fullName &&
      other.customerNote == customerNote &&
      other.usePackageItems == usePackageItems &&
      other.privacyNoticeAcknowledged == privacyNoticeAcknowledged &&
      other.privacyNoticeVersion == privacyNoticeVersion &&
      other.marketingConsent == marketingConsent &&
      other.messageChannel == messageChannel;

    @override
    int get hashCode =>
        items.hashCode +
        sameStaffForAll.hashCode +
        startUtc.hashCode +
        fullName.hashCode +
        (customerNote == null ? 0 : customerNote.hashCode) +
        usePackageItems.hashCode +
        privacyNoticeAcknowledged.hashCode +
        privacyNoticeVersion.hashCode +
        marketingConsent.hashCode +
        messageChannel.hashCode;

  factory PublicAppointmentCreate.fromJson(Map<String, dynamic> json) => _$PublicAppointmentCreateFromJson(json);

  Map<String, dynamic> toJson() => _$PublicAppointmentCreateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


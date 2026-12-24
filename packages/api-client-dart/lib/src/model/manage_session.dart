//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/manage_session_brand.dart';
import 'package:omvila_api/src/model/manage_session_membership.dart';
import 'package:omvila_api/src/model/subscription_banner.dart';
import 'package:omvila_api/src/model/manage_suspension.dart';
import 'package:omvila_api/src/model/message_channels.dart';
import 'package:omvila_api/src/model/manage_session_user.dart';
import 'package:omvila_api/src/model/branch_ref.dart';
import 'package:omvila_api/src/model/manage_session_sms_credits.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'manage_session.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ManageSession {
  /// Returns a new [ManageSession] instance.
  ManageSession({

    required  this.user,

    required  this.brand,

     this.suspension,

     this.messageChannels,

     this.googleCalendarEnabled,

    required  this.membership,

    required  this.permissions,

    required  this.branches,

    required  this.subscription,

     this.smsCredits,
  });

  @JsonKey(
    
    name: r'user',
    required: true,
    includeIfNull: false,
  )


  final ManageSessionUser user;



  @JsonKey(
    
    name: r'brand',
    required: true,
    includeIfNull: false,
  )


  final ManageSessionBrand brand;



      /// Askı bilgisi (\"Hesabınız askıda\" ekranı); marka askıda değilse null. Alan yoksa (eski sunucu) istemci brand.status'a bakar.
  @JsonKey(
    
    name: r'suspension',
    required: false,
    includeIfNull: false,
  )


  final ManageSuspension? suspension;



  @JsonKey(
    
    name: r'messageChannels',
    required: false,
    includeIfNull: false,
  )


  final MessageChannels? messageChannels;



      /// Google Takvim sağlayıcısı açık mı (K7, T-181). false iken manageGetGoogleCalendarConnectUrl bağlantı adresi vermez; istemci Personel'deki Google Takvim kartını ve işletme uygulamasındaki \"Google Takvim bağlantısı\" satırını göstermez. Sunucu her zaman yazar; alan yoksa (eski sunucu) istemci açık kabul eder. 
  @JsonKey(
    
    name: r'googleCalendarEnabled',
    required: false,
    includeIfNull: false,
  )


  final bool? googleCalendarEnabled;



  @JsonKey(
    
    name: r'membership',
    required: true,
    includeIfNull: false,
  )


  final ManageSessionMembership membership;



      /// Rolün izinleri. Personel rolünde appointment.cancel ve appointment.deposit.mark yalnız markanın \"Personele ek yetkiler\" anahtarı açıkken yer alır (manageGetStaffPermissionSettings; T-162). 
  @JsonKey(
    
    name: r'permissions',
    required: true,
    includeIfNull: false,
  )


  final List<String> permissions;



  @JsonKey(
    
    name: r'branches',
    required: true,
    includeIfNull: false,
  )


  final List<BranchRef> branches;



  @JsonKey(
    
    name: r'subscription',
    required: true,
    includeIfNull: false,
  )


  final SubscriptionBanner subscription;



  @JsonKey(
    
    name: r'smsCredits',
    required: false,
    includeIfNull: false,
  )


  final ManageSessionSmsCredits? smsCredits;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ManageSession &&
      other.user == user &&
      other.brand == brand &&
      other.suspension == suspension &&
      other.messageChannels == messageChannels &&
      other.googleCalendarEnabled == googleCalendarEnabled &&
      other.membership == membership &&
      other.permissions == permissions &&
      other.branches == branches &&
      other.subscription == subscription &&
      other.smsCredits == smsCredits;

    @override
    int get hashCode =>
        user.hashCode +
        brand.hashCode +
        (suspension == null ? 0 : suspension.hashCode) +
        messageChannels.hashCode +
        googleCalendarEnabled.hashCode +
        membership.hashCode +
        permissions.hashCode +
        branches.hashCode +
        subscription.hashCode +
        smsCredits.hashCode;

  factory ManageSession.fromJson(Map<String, dynamic> json) => _$ManageSessionFromJson(json);

  Map<String, dynamic> toJson() => _$ManageSessionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/brand_closure_request_status.dart';
import 'package:omvila_api/src/model/subscription_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_closure_summary.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandClosureSummary {
  /// Returns a new [AdminBrandClosureSummary] instance.
  AdminBrandClosureSummary({

    required  this.status,

    required  this.ownerName,

    required  this.notifyEmail,

    required  this.subscriptionStatus,

    required  this.archiveAfterDays,

    required  this.resolvedUtc,

    required  this.resolvedByName,

    required  this.message,

    required  this.version,
  });

  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BrandClosureRequestStatus.unknownDefaultOpenApi,
  )


  final BrandClosureRequestStatus status;



      /// Talebi gönderen işletme sahibi (kullanıcı adı); ad yoksa null
  @JsonKey(
    
    name: r'ownerName',
    required: true,
    includeIfNull: true,
  )


  final String? ownerName;



      /// Sahibe bilginin gideceği işletme e-postası; yoksa null (e-posta gitmez, ekip sahibi arar)
  @JsonKey(
    
    name: r'notifyEmail',
    required: true,
    includeIfNull: true,
  )


  final String? notifyEmail;



  @JsonKey(
    
    name: r'subscriptionStatus',
    required: true,
    includeIfNull: false,
  unknownEnumValue: SubscriptionStatus.unknownDefaultOpenApi,
  )


  final SubscriptionStatus subscriptionStatus;



      /// Kapatılınca marka kaç gün sonra arşivlenir (CancelledArchiveDays; POnayKapatmaOnayla \"30 gün sonra marka arşivlenir\")
          // minimum: 1
  @JsonKey(
    
    name: r'archiveAfterDays',
    required: true,
    includeIfNull: false,
  )


  final int archiveAfterDays;



      /// Sonuçlandığı an; Pending'de null
  @JsonKey(
    
    name: r'resolvedUtc',
    required: true,
    includeIfNull: true,
  )


  final DateTime? resolvedUtc;



      /// Sonuçlandıran platform kullanıcısı; Pending'de null
  @JsonKey(
    
    name: r'resolvedByName',
    required: true,
    includeIfNull: true,
  )


  final String? resolvedByName;



      /// Ret nedeni (sahibe e-postayla gider); diğer durumlarda null
  @JsonKey(
    
    name: r'message',
    required: true,
    includeIfNull: true,
  )


  final String? message;



      /// Kaynak sürümü (ETag ile aynı değer)
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandClosureSummary &&
      other.status == status &&
      other.ownerName == ownerName &&
      other.notifyEmail == notifyEmail &&
      other.subscriptionStatus == subscriptionStatus &&
      other.archiveAfterDays == archiveAfterDays &&
      other.resolvedUtc == resolvedUtc &&
      other.resolvedByName == resolvedByName &&
      other.message == message &&
      other.version == version;

    @override
    int get hashCode =>
        status.hashCode +
        (ownerName == null ? 0 : ownerName.hashCode) +
        (notifyEmail == null ? 0 : notifyEmail.hashCode) +
        subscriptionStatus.hashCode +
        archiveAfterDays.hashCode +
        (resolvedUtc == null ? 0 : resolvedUtc.hashCode) +
        (resolvedByName == null ? 0 : resolvedByName.hashCode) +
        (message == null ? 0 : message.hashCode) +
        version.hashCode;

  factory AdminBrandClosureSummary.fromJson(Map<String, dynamic> json) => _$AdminBrandClosureSummaryFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandClosureSummaryToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


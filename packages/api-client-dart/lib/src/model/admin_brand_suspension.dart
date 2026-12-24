//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_suspension.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandSuspension {
  /// Returns a new [AdminBrandSuspension] instance.
  AdminBrandSuspension({

    required  this.suspendedUtc,

    required  this.suspendedByName,

    required  this.noticeGiven,

    required  this.messageToBrand,

    required  this.reason,

    required  this.unmarkedAppointmentCount,
  });

      /// \"Askıya alındı\"
  @JsonKey(
    
    name: r'suspendedUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime suspendedUtc;



      /// Askıya alan platform kullanıcısı
  @JsonKey(
    
    name: r'suspendedByName',
    required: true,
    includeIfNull: true,
  )


  final String? suspendedByName;



      /// \"Bildirim\": true \"Önceden bildirildi\", false \"Acil durum\"
  @JsonKey(
    
    name: r'noticeGiven',
    required: true,
    includeIfNull: true,
  )


  final bool? noticeGiven;



      /// \"Salona yazılan not\"
  @JsonKey(
    
    name: r'messageToBrand',
    required: true,
    includeIfNull: false,
  )


  final String messageToBrand;



      /// \"İç neden\"; salon görmez
  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: true,
  )


  final String? reason;



      /// Askıdayken saati geçen ve Onaylandı kalan randevu; yeniden açılınca salon işaretler (\"Askıdayken saati geçen 4 randevu\")
          // minimum: 0
  @JsonKey(
    
    name: r'unmarkedAppointmentCount',
    required: true,
    includeIfNull: false,
  )


  final int unmarkedAppointmentCount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandSuspension &&
      other.suspendedUtc == suspendedUtc &&
      other.suspendedByName == suspendedByName &&
      other.noticeGiven == noticeGiven &&
      other.messageToBrand == messageToBrand &&
      other.reason == reason &&
      other.unmarkedAppointmentCount == unmarkedAppointmentCount;

    @override
    int get hashCode =>
        suspendedUtc.hashCode +
        (suspendedByName == null ? 0 : suspendedByName.hashCode) +
        (noticeGiven == null ? 0 : noticeGiven.hashCode) +
        messageToBrand.hashCode +
        (reason == null ? 0 : reason.hashCode) +
        unmarkedAppointmentCount.hashCode;

  factory AdminBrandSuspension.fromJson(Map<String, dynamic> json) => _$AdminBrandSuspensionFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandSuspensionToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


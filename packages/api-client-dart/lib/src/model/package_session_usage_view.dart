//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'package_session_usage_view.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class PackageSessionUsageView {
  /// Returns a new [PackageSessionUsageView] instance.
  PackageSessionUsageView({

    required  this.usageId,

    required  this.appointmentId,

    required  this.serviceName,

     this.staffName,

    required  this.appointmentStartUtc,

    required  this.usedUtc,

    required  this.isNoShow,

     this.revertedUtc,

     this.revertReason,
  });

      /// manageRestorePackageSession yolundaki kimlik
  @JsonKey(
    
    name: r'usageId',
    required: true,
    includeIfNull: false,
  )


  final String usageId;



  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'serviceName',
    required: true,
    includeIfNull: false,
  )


  final String serviceName;



      /// Randevunun personeli (\"Fön · Defne Kaya\")
  @JsonKey(
    
    name: r'staffName',
    required: false,
    includeIfNull: false,
  )


  final String? staffName;



  @JsonKey(
    
    name: r'appointmentStartUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime appointmentStartUtc;



  @JsonKey(
    
    name: r'usedUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime usedUtc;



      /// Randevu Gelmedi; geri dönmemişse seans yanmıştır (\"Seans geri ver\" adayı)
  @JsonKey(
    
    name: r'isNoShow',
    required: true,
    includeIfNull: false,
  )


  final bool isNoShow;



  @JsonKey(
    
    name: r'revertedUtc',
    required: false,
    includeIfNull: false,
  )


  final DateTime? revertedUtc;



      /// Geri dönüş nedeni; AppointmentCancelled = randevu iptal edildi, RestoredBySalon = Gelmedi'de salon geri verdi
  @JsonKey(
    
    name: r'revertReason',
    required: false,
    includeIfNull: false,
  unknownEnumValue: PackageSessionUsageViewRevertReasonEnum.unknownDefaultOpenApi,
  )


  final PackageSessionUsageViewRevertReasonEnum? revertReason;





    @override
    bool operator ==(Object other) => identical(this, other) || other is PackageSessionUsageView &&
      other.usageId == usageId &&
      other.appointmentId == appointmentId &&
      other.serviceName == serviceName &&
      other.staffName == staffName &&
      other.appointmentStartUtc == appointmentStartUtc &&
      other.usedUtc == usedUtc &&
      other.isNoShow == isNoShow &&
      other.revertedUtc == revertedUtc &&
      other.revertReason == revertReason;

    @override
    int get hashCode =>
        usageId.hashCode +
        appointmentId.hashCode +
        serviceName.hashCode +
        (staffName == null ? 0 : staffName.hashCode) +
        appointmentStartUtc.hashCode +
        usedUtc.hashCode +
        isNoShow.hashCode +
        (revertedUtc == null ? 0 : revertedUtc.hashCode) +
        (revertReason == null ? 0 : revertReason.hashCode);

  factory PackageSessionUsageView.fromJson(Map<String, dynamic> json) => _$PackageSessionUsageViewFromJson(json);

  Map<String, dynamic> toJson() => _$PackageSessionUsageViewToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Geri dönüş nedeni; AppointmentCancelled = randevu iptal edildi, RestoredBySalon = Gelmedi'de salon geri verdi
enum PackageSessionUsageViewRevertReasonEnum {
@JsonValue(r'AppointmentCancelled')
appointmentCancelled(r'AppointmentCancelled'),
@JsonValue(r'RestoredBySalon')
restoredBySalon(r'RestoredBySalon'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const PackageSessionUsageViewRevertReasonEnum(this.value);

final String value;

@override
String toString() => value;
}



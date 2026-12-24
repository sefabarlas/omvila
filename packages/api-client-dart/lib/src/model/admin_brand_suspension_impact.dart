//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_suspension_impact.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandSuspensionImpact {
  /// Returns a new [AdminBrandSuspensionImpact] instance.
  AdminBrandSuspensionImpact({

    required  this.upcomingAppointmentCount,

    required  this.pendingAppointmentCount,
  });

      /// Başlangıcı gelmemiş Onaylandı randevu (\"Yaklaşan 18 randevu\"); askıda sürer
          // minimum: 0
  @JsonKey(
    
    name: r'upcomingAppointmentCount',
    required: true,
    includeIfNull: false,
  )


  final int upcomingAppointmentCount;



      /// Onay veya kapora bekleyen talep (PendingApproval); süresi dolunca iptal olur
          // minimum: 0
  @JsonKey(
    
    name: r'pendingAppointmentCount',
    required: true,
    includeIfNull: false,
  )


  final int pendingAppointmentCount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandSuspensionImpact &&
      other.upcomingAppointmentCount == upcomingAppointmentCount &&
      other.pendingAppointmentCount == pendingAppointmentCount;

    @override
    int get hashCode =>
        upcomingAppointmentCount.hashCode +
        pendingAppointmentCount.hashCode;

  factory AdminBrandSuspensionImpact.fromJson(Map<String, dynamic> json) => _$AdminBrandSuspensionImpactFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandSuspensionImpactToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


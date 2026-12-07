//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'staff_permission_settings.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StaffPermissionSettings {
  /// Returns a new [StaffPermissionSettings] instance.
  StaffPermissionSettings({

    required  this.staffCanCancelOwnAppointments,

    required  this.staffCanMarkDeposit,

    required  this.version,
  });

      /// Personel kendi kalemi olan Onaylandı randevuyu iptal edebilir (appointment.cancel, K*)
  @JsonKey(
    
    name: r'staffCanCancelOwnAppointments',
    required: true,
    includeIfNull: false,
  )


  final bool staffCanCancelOwnAppointments;



      /// Personel kendi randevusunda \"Kapora geldi\" ve \"Hatırlat\" kullanabilir (appointment.deposit.mark, K*)
  @JsonKey(
    
    name: r'staffCanMarkDeposit',
    required: true,
    includeIfNull: false,
  )


  final bool staffCanMarkDeposit;



      /// ETag ile aynı sürüm
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StaffPermissionSettings &&
      other.staffCanCancelOwnAppointments == staffCanCancelOwnAppointments &&
      other.staffCanMarkDeposit == staffCanMarkDeposit &&
      other.version == version;

    @override
    int get hashCode =>
        staffCanCancelOwnAppointments.hashCode +
        staffCanMarkDeposit.hashCode +
        version.hashCode;

  factory StaffPermissionSettings.fromJson(Map<String, dynamic> json) => _$StaffPermissionSettingsFromJson(json);

  Map<String, dynamic> toJson() => _$StaffPermissionSettingsToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


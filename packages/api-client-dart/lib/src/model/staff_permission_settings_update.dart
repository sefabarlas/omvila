//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'staff_permission_settings_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class StaffPermissionSettingsUpdate {
  /// Returns a new [StaffPermissionSettingsUpdate] instance.
  StaffPermissionSettingsUpdate({

    required  this.staffCanCancelOwnAppointments,

    required  this.staffCanMarkDeposit,
  });

  @JsonKey(
    
    name: r'staffCanCancelOwnAppointments',
    required: true,
    includeIfNull: false,
  )


  final bool staffCanCancelOwnAppointments;



  @JsonKey(
    
    name: r'staffCanMarkDeposit',
    required: true,
    includeIfNull: false,
  )


  final bool staffCanMarkDeposit;





    @override
    bool operator ==(Object other) => identical(this, other) || other is StaffPermissionSettingsUpdate &&
      other.staffCanCancelOwnAppointments == staffCanCancelOwnAppointments &&
      other.staffCanMarkDeposit == staffCanMarkDeposit;

    @override
    int get hashCode =>
        staffCanCancelOwnAppointments.hashCode +
        staffCanMarkDeposit.hashCode;

  factory StaffPermissionSettingsUpdate.fromJson(Map<String, dynamic> json) => _$StaffPermissionSettingsUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$StaffPermissionSettingsUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


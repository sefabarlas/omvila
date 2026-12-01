//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_appointment_row_item.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerAppointmentRowItem {
  /// Returns a new [CustomerAppointmentRowItem] instance.
  CustomerAppointmentRowItem({

    required  this.serviceName,

    required  this.fromPackage,
  });

  @JsonKey(
    
    name: r'serviceName',
    required: true,
    includeIfNull: false,
  )


  final String serviceName;



      /// Kalem müşterinin paketinden düşüldü
  @JsonKey(
    
    name: r'fromPackage',
    required: true,
    includeIfNull: false,
  )


  final bool fromPackage;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerAppointmentRowItem &&
      other.serviceName == serviceName &&
      other.fromPackage == fromPackage;

    @override
    int get hashCode =>
        serviceName.hashCode +
        fromPackage.hashCode;

  factory CustomerAppointmentRowItem.fromJson(Map<String, dynamic> json) => _$CustomerAppointmentRowItemFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerAppointmentRowItemToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:omvila_api/src/model/appointment_status.dart';
import 'package:omvila_api/src/model/customer_appointment_row_item.dart';
import 'package:omvila_api/src/model/display_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_appointment_row.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerAppointmentRow {
  /// Returns a new [CustomerAppointmentRow] instance.
  CustomerAppointmentRow({

    required  this.appointmentId,

    required  this.branchId,

    required  this.startUtc,

    required  this.status,

    required  this.displayStatus,

    required  this.serviceNames,

     this.items,

    required  this.staffNames,

     this.staffIds,

    required  this.total,

     this.payable,
  });

  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



  @JsonKey(
    
    name: r'branchId',
    required: true,
    includeIfNull: false,
  )


  final String branchId;



  @JsonKey(
    
    name: r'startUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime startUtc;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AppointmentStatus.unknownDefaultOpenApi,
  )


  final AppointmentStatus status;



  @JsonKey(
    
    name: r'displayStatus',
    required: true,
    includeIfNull: false,
  unknownEnumValue: DisplayStatus.unknownDefaultOpenApi,
  )


  final DisplayStatus displayStatus;



  @JsonKey(
    
    name: r'serviceNames',
    required: true,
    includeIfNull: false,
  )


  final List<String> serviceNames;



      /// Kalemler serviceNames ile aynı sırada; paketten düşülen kalem \"Fön (paket)\" gösterilir
  @JsonKey(
    
    name: r'items',
    required: false,
    includeIfNull: false,
  )


  final List<CustomerAppointmentRowItem>? items;



  @JsonKey(
    
    name: r'staffNames',
    required: true,
    includeIfNull: false,
  )


  final List<String> staffNames;



      /// Personel kimlikleri staffNames ile aynı sırada; OMVILA İşletme müşteri kartında oturumdaki personelin randevusu \"sizinle\" gösterilir (MusteriKartiYeni)
  @JsonKey(
    
    name: r'staffIds',
    required: false,
    includeIfNull: false,
  )


  final List<String>? staffIds;



  @JsonKey(
    
    name: r'total',
    required: true,
    includeIfNull: false,
  )


  final Money total;



      /// Tutar sütunu; total'dan paketten düşülen (iptal edilmemiş) kalemler çıkarılmış hâli (\"Fön (paket) · 0 ₺\")
  @JsonKey(
    
    name: r'payable',
    required: false,
    includeIfNull: false,
  )


  final Money? payable;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerAppointmentRow &&
      other.appointmentId == appointmentId &&
      other.branchId == branchId &&
      other.startUtc == startUtc &&
      other.status == status &&
      other.displayStatus == displayStatus &&
      other.serviceNames == serviceNames &&
      other.items == items &&
      other.staffNames == staffNames &&
      other.staffIds == staffIds &&
      other.total == total &&
      other.payable == payable;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        branchId.hashCode +
        startUtc.hashCode +
        status.hashCode +
        displayStatus.hashCode +
        serviceNames.hashCode +
        items.hashCode +
        staffNames.hashCode +
        staffIds.hashCode +
        total.hashCode +
        payable.hashCode;

  factory CustomerAppointmentRow.fromJson(Map<String, dynamic> json) => _$CustomerAppointmentRowFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerAppointmentRowToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


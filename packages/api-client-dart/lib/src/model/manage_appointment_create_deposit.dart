//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/money.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'manage_appointment_create_deposit.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class ManageAppointmentCreateDeposit {
  /// Returns a new [ManageAppointmentCreateDeposit] instance.
  ManageAppointmentCreateDeposit({

     this.amount,
  });

      /// Salonun girdiği kapora tutarı; verilmezse hizmet ayarından
  @JsonKey(
    
    name: r'amount',
    required: false,
    includeIfNull: false,
  )


  final Money? amount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is ManageAppointmentCreateDeposit &&
      other.amount == amount;

    @override
    int get hashCode =>
        amount.hashCode;

  factory ManageAppointmentCreateDeposit.fromJson(Map<String, dynamic> json) => _$ManageAppointmentCreateDepositFromJson(json);

  Map<String, dynamic> toJson() => _$ManageAppointmentCreateDepositToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


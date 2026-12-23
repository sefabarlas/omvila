//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_usage_week.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandUsageWeek {
  /// Returns a new [AdminBrandUsageWeek] instance.
  AdminBrandUsageWeek({

    required  this.weekStart,

    required  this.appointmentCount,

    required  this.onlineCount,
  });

      /// Haftanın Pazartesi günü
  @JsonKey(
    
    name: r'weekStart',
    required: true,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime weekStart;



      /// Randevu (taslak ve iptal hariç)
          // minimum: 0
  @JsonKey(
    
    name: r'appointmentCount',
    required: true,
    includeIfNull: false,
  )


  final int appointmentCount;



      /// Bunların online alınanı
          // minimum: 0
  @JsonKey(
    
    name: r'onlineCount',
    required: true,
    includeIfNull: false,
  )


  final int onlineCount;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandUsageWeek &&
      other.weekStart == weekStart &&
      other.appointmentCount == appointmentCount &&
      other.onlineCount == onlineCount;

    @override
    int get hashCode =>
        weekStart.hashCode +
        appointmentCount.hashCode +
        onlineCount.hashCode;

  factory AdminBrandUsageWeek.fromJson(Map<String, dynamic> json) => _$AdminBrandUsageWeekFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandUsageWeekToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


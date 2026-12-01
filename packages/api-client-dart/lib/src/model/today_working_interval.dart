//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'today_working_interval.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class TodayWorkingInterval {
  /// Returns a new [TodayWorkingInterval] instance.
  TodayWorkingInterval({

    required  this.startUtc,

    required  this.endUtc,
  });

      /// Başlangıç
  @JsonKey(
    
    name: r'startUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime startUtc;



      /// Bitiş
  @JsonKey(
    
    name: r'endUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime endUtc;





    @override
    bool operator ==(Object other) => identical(this, other) || other is TodayWorkingInterval &&
      other.startUtc == startUtc &&
      other.endUtc == endUtc;

    @override
    int get hashCode =>
        startUtc.hashCode +
        endUtc.hashCode;

  factory TodayWorkingInterval.fromJson(Map<String, dynamic> json) => _$TodayWorkingIntervalFromJson(json);

  Map<String, dynamic> toJson() => _$TodayWorkingIntervalToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


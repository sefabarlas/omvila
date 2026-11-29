//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/time_interval.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'working_hours_override_update.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class WorkingHoursOverrideUpdate {
  /// Returns a new [WorkingHoursOverrideUpdate] instance.
  WorkingHoursOverrideUpdate({

    required  this.fromDate,

     this.toDate,

    required  this.kind,

    required  this.isClosed,

     this.intervals,

     this.note,

     this.replaceIds,
  });

  @JsonKey(
    
    name: r'fromDate',
    required: true,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime fromDate;



      /// Çok günlük kapanış için (Ramazan Bayramı · 3 gün)
  @JsonKey(
    
    name: r'toDate',
    required: false,
    includeIfNull: false,
  )
  @DateOnlyConverter()


  final DateTime? toDate;



  @JsonKey(
    
    name: r'kind',
    required: true,
    includeIfNull: false,
  unknownEnumValue: WorkingHoursOverrideUpdateKindEnum.unknownDefaultOpenApi,
  )


  final WorkingHoursOverrideUpdateKindEnum kind;



  @JsonKey(
    
    name: r'isClosed',
    required: true,
    includeIfNull: false,
  )


  final bool isClosed;



  @JsonKey(
    
    name: r'intervals',
    required: false,
    includeIfNull: false,
  )


  final List<TimeInterval>? intervals;



  @JsonKey(
    
    name: r'note',
    required: false,
    includeIfNull: true,
  )


  final String? note;



      /// Çok günlük satırda yoldaki kimlik dışındaki günlerin kimlikleri; hepsi kaldırılır
  @JsonKey(
    
    name: r'replaceIds',
    required: false,
    includeIfNull: false,
  )


  final List<String>? replaceIds;





    @override
    bool operator ==(Object other) => identical(this, other) || other is WorkingHoursOverrideUpdate &&
      other.fromDate == fromDate &&
      other.toDate == toDate &&
      other.kind == kind &&
      other.isClosed == isClosed &&
      other.intervals == intervals &&
      other.note == note &&
      other.replaceIds == replaceIds;

    @override
    int get hashCode =>
        fromDate.hashCode +
        toDate.hashCode +
        kind.hashCode +
        isClosed.hashCode +
        intervals.hashCode +
        (note == null ? 0 : note.hashCode) +
        replaceIds.hashCode;

  factory WorkingHoursOverrideUpdate.fromJson(Map<String, dynamic> json) => _$WorkingHoursOverrideUpdateFromJson(json);

  Map<String, dynamic> toJson() => _$WorkingHoursOverrideUpdateToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

enum WorkingHoursOverrideUpdateKindEnum {
@JsonValue(r'Holiday')
holiday(r'Holiday'),
@JsonValue(r'Closure')
closure(r'Closure'),
@JsonValue(r'ExtraOpening')
extraOpening(r'ExtraOpening'),
@JsonValue(r'ShortDay')
shortDay(r'ShortDay'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const WorkingHoursOverrideUpdateKindEnum(this.value);

final String value;

@override
String toString() => value;
}



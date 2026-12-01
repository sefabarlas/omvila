//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'overview_no_show.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class OverviewNoShow {
  /// Returns a new [OverviewNoShow] instance.
  OverviewNoShow({

    required  this.appointmentId,

    required  this.startUtc,

    required  this.customerName,

    required  this.version,
  });

      /// Randevu
  @JsonKey(
    
    name: r'appointmentId',
    required: true,
    includeIfNull: false,
  )


  final String appointmentId;



      /// Randevu başlangıcı (\"12:30 randevusu\"; şubenin saat diliminde gösterilir)
  @JsonKey(
    
    name: r'startUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime startUtc;



      /// Müşteri adı
  @JsonKey(
    
    name: r'customerName',
    required: true,
    includeIfNull: false,
  )


  final String customerName;



      /// Randevunun ETag değeri; \"Geldiyse geri al\" (manageUndoNoShow) If-Match olarak gönderir
  @JsonKey(
    
    name: r'version',
    required: true,
    includeIfNull: false,
  )


  final String version;





    @override
    bool operator ==(Object other) => identical(this, other) || other is OverviewNoShow &&
      other.appointmentId == appointmentId &&
      other.startUtc == startUtc &&
      other.customerName == customerName &&
      other.version == version;

    @override
    int get hashCode =>
        appointmentId.hashCode +
        startUtc.hashCode +
        customerName.hashCode +
        version.hashCode;

  factory OverviewNoShow.fromJson(Map<String, dynamic> json) => _$OverviewNoShowFromJson(json);

  Map<String, dynamic> toJson() => _$OverviewNoShowToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


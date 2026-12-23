//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_timeline.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandTimeline {
  /// Returns a new [AdminBrandTimeline] instance.
  AdminBrandTimeline({

    required  this.signedUpUtc,

    required  this.firstServiceUtc,

    required  this.firstAppointmentUtc,

    required  this.firstOnlineAppointmentUtc,

    required  this.firstSubscriptionPaymentUtc,
  });

      /// Kayıt
  @JsonKey(
    
    name: r'signedUpUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime signedUpUtc;



      /// İlk hizmetin eklendiği an
  @JsonKey(
    
    name: r'firstServiceUtc',
    required: true,
    includeIfNull: true,
  )


  final DateTime? firstServiceUtc;



      /// İlk randevunun oluşturulduğu an
  @JsonKey(
    
    name: r'firstAppointmentUtc',
    required: true,
    includeIfNull: true,
  )


  final DateTime? firstAppointmentUtc;



      /// İlk online randevunun oluşturulduğu an
  @JsonKey(
    
    name: r'firstOnlineAppointmentUtc',
    required: true,
    includeIfNull: true,
  )


  final DateTime? firstOnlineAppointmentUtc;



      /// İlk abonelik ödemesi
  @JsonKey(
    
    name: r'firstSubscriptionPaymentUtc',
    required: true,
    includeIfNull: true,
  )


  final DateTime? firstSubscriptionPaymentUtc;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandTimeline &&
      other.signedUpUtc == signedUpUtc &&
      other.firstServiceUtc == firstServiceUtc &&
      other.firstAppointmentUtc == firstAppointmentUtc &&
      other.firstOnlineAppointmentUtc == firstOnlineAppointmentUtc &&
      other.firstSubscriptionPaymentUtc == firstSubscriptionPaymentUtc;

    @override
    int get hashCode =>
        signedUpUtc.hashCode +
        (firstServiceUtc == null ? 0 : firstServiceUtc.hashCode) +
        (firstAppointmentUtc == null ? 0 : firstAppointmentUtc.hashCode) +
        (firstOnlineAppointmentUtc == null ? 0 : firstOnlineAppointmentUtc.hashCode) +
        (firstSubscriptionPaymentUtc == null ? 0 : firstSubscriptionPaymentUtc.hashCode);

  factory AdminBrandTimeline.fromJson(Map<String, dynamic> json) => _$AdminBrandTimelineFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandTimelineToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


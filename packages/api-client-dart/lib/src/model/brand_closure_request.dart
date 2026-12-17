//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/brand_closure_request_status.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'brand_closure_request.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class BrandClosureRequest {
  /// Returns a new [BrandClosureRequest] instance.
  BrandClosureRequest({

    required  this.id,

    required  this.status,

    required  this.requestedUtc,

    required  this.notifyEmail,

    required  this.archiveAfterDays,
  });

  @JsonKey(
    
    name: r'id',
    required: true,
    includeIfNull: false,
  )


  final String id;



  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: BrandClosureRequestStatus.unknownDefaultOpenApi,
  )


  final BrandClosureRequestStatus status;



      /// \"Gönderildi\"
  @JsonKey(
    
    name: r'requestedUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime requestedUtc;



      /// Bilginin gideceği işletme e-postası (\"E-posta\"); yoksa null
  @JsonKey(
    
    name: r'notifyEmail',
    required: true,
    includeIfNull: true,
  )


  final String? notifyEmail;



      /// Kapatılınca verilerin salt okunur kaldığı gün sayısı (CancelledArchiveDays; \"Veriler 30 gün salt okunur kalır\")
          // minimum: 1
  @JsonKey(
    
    name: r'archiveAfterDays',
    required: true,
    includeIfNull: false,
  )


  final int archiveAfterDays;





    @override
    bool operator ==(Object other) => identical(this, other) || other is BrandClosureRequest &&
      other.id == id &&
      other.status == status &&
      other.requestedUtc == requestedUtc &&
      other.notifyEmail == notifyEmail &&
      other.archiveAfterDays == archiveAfterDays;

    @override
    int get hashCode =>
        id.hashCode +
        status.hashCode +
        requestedUtc.hashCode +
        (notifyEmail == null ? 0 : notifyEmail.hashCode) +
        archiveAfterDays.hashCode;

  factory BrandClosureRequest.fromJson(Map<String, dynamic> json) => _$BrandClosureRequestFromJson(json);

  Map<String, dynamic> toJson() => _$BrandClosureRequestToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


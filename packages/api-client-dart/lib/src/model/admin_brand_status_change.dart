//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_brand_status_change.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminBrandStatusChange {
  /// Returns a new [AdminBrandStatusChange] instance.
  AdminBrandStatusChange({

    required  this.status,

    required  this.reason,

     this.messageToBrand,

     this.noticeGiven,
  });

      /// Suspended \"Askıya al\", Active \"Yeniden aç\" (marka askıdan önceki durumuna döner)
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AdminBrandStatusChangeStatusEnum.unknownDefaultOpenApi,
  )


  final AdminBrandStatusChangeStatusEnum status;



      /// \"İç neden\"; denetime yazılır, salon görmez
  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  )


  final String reason;



      /// \"Salona yazılacak not\"; sahibe e-postayla gider ve kapanan panelde görünür. Suspended isteğinde zorunlu, Active isteğinde yok sayılır
  @JsonKey(
    
    name: r'messageToBrand',
    required: false,
    includeIfNull: false,
  )


  final String? messageToBrand;



      /// \"Bildirim\": true \"Önceden bildirildi\", false \"Acil durum\"; denetime yazılır. Suspended isteğinde zorunlu, Active isteğinde yok sayılır
  @JsonKey(
    
    name: r'noticeGiven',
    required: false,
    includeIfNull: false,
  )


  final bool? noticeGiven;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminBrandStatusChange &&
      other.status == status &&
      other.reason == reason &&
      other.messageToBrand == messageToBrand &&
      other.noticeGiven == noticeGiven;

    @override
    int get hashCode =>
        status.hashCode +
        reason.hashCode +
        messageToBrand.hashCode +
        noticeGiven.hashCode;

  factory AdminBrandStatusChange.fromJson(Map<String, dynamic> json) => _$AdminBrandStatusChangeFromJson(json);

  Map<String, dynamic> toJson() => _$AdminBrandStatusChangeToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Suspended \"Askıya al\", Active \"Yeniden aç\" (marka askıdan önceki durumuna döner)
enum AdminBrandStatusChangeStatusEnum {
@JsonValue(r'Active')
active(r'Active'),
@JsonValue(r'Suspended')
suspended(r'Suspended'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AdminBrandStatusChangeStatusEnum(this.value);

final String value;

@override
String toString() => value;
}



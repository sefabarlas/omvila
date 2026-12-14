//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'undelivered_message.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class UndeliveredMessage {
  /// Returns a new [UndeliveredMessage] instance.
  UndeliveredMessage({

    required  this.eventCode,

    required  this.autoCancelDisabled,
  });

      /// Olay kodu (docs/standartlar/bildirimler.md), ör. deposit.awaiting. İstemci mesaj adını bundan üretir; bilinmeyen kodda genel ad yazar
  @JsonKey(
    
    name: r'eventCode',
    required: true,
    includeIfNull: false,
  )


  final String eventCode;



      /// Kapora isteği ulaşmadı: randevu siz işlem yapana kadar iptal olmaz (\"Otomatik iptal: Kapalı\")
  @JsonKey(
    
    name: r'autoCancelDisabled',
    required: true,
    includeIfNull: false,
  )


  final bool autoCancelDisabled;





    @override
    bool operator ==(Object other) => identical(this, other) || other is UndeliveredMessage &&
      other.eventCode == eventCode &&
      other.autoCancelDisabled == autoCancelDisabled;

    @override
    int get hashCode =>
        eventCode.hashCode +
        autoCancelDisabled.hashCode;

  factory UndeliveredMessage.fromJson(Map<String, dynamic> json) => _$UndeliveredMessageFromJson(json);

  Map<String, dynamic> toJson() => _$UndeliveredMessageToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}


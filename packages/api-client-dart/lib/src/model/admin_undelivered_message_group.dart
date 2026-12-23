//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:omvila_api/src/model/admin_undelivered_message_reason.dart';
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'admin_undelivered_message_group.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class AdminUndeliveredMessageGroup {
  /// Returns a new [AdminUndeliveredMessageGroup] instance.
  AdminUndeliveredMessageGroup({

    required  this.reason,

    required  this.channel,

    required  this.count,

    required  this.lastOccurredUtc,
  });

  @JsonKey(
    
    name: r'reason',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AdminUndeliveredMessageReason.unknownDefaultOpenApi,
  )


  final AdminUndeliveredMessageReason reason;



      /// Kanal
  @JsonKey(
    
    name: r'channel',
    required: true,
    includeIfNull: false,
  unknownEnumValue: AdminUndeliveredMessageGroupChannelEnum.unknownDefaultOpenApi,
  )


  final AdminUndeliveredMessageGroupChannelEnum channel;



      /// Mesaj sayısı
          // minimum: 1
  @JsonKey(
    
    name: r'count',
    required: true,
    includeIfNull: false,
  )


  final int count;



      /// \"Son\"
  @JsonKey(
    
    name: r'lastOccurredUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime lastOccurredUtc;





    @override
    bool operator ==(Object other) => identical(this, other) || other is AdminUndeliveredMessageGroup &&
      other.reason == reason &&
      other.channel == channel &&
      other.count == count &&
      other.lastOccurredUtc == lastOccurredUtc;

    @override
    int get hashCode =>
        reason.hashCode +
        channel.hashCode +
        count.hashCode +
        lastOccurredUtc.hashCode;

  factory AdminUndeliveredMessageGroup.fromJson(Map<String, dynamic> json) => _$AdminUndeliveredMessageGroupFromJson(json);

  Map<String, dynamic> toJson() => _$AdminUndeliveredMessageGroupToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Kanal
enum AdminUndeliveredMessageGroupChannelEnum {
@JsonValue(r'Sms')
sms(r'Sms'),
@JsonValue(r'WhatsApp')
whatsApp(r'WhatsApp'),
@JsonValue(r'Push')
push(r'Push'),
@JsonValue(r'Email')
email(r'Email'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const AdminUndeliveredMessageGroupChannelEnum(this.value);

final String value;

@override
String toString() => value;
}



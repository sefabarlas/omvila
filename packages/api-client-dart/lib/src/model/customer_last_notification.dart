//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:copy_with_extension/copy_with_extension.dart';
import 'package:json_annotation/json_annotation.dart';
// ignore: unused_import
import 'package:omvila_api/src/date_only.dart';

part 'customer_last_notification.g.dart';


@CopyWith()
@JsonSerializable(
  checked: true,
  createToJson: true,
  disallowUnrecognizedKeys: false,
  explicitToJson: true,
)
class CustomerLastNotification {
  /// Returns a new [CustomerLastNotification] instance.
  CustomerLastNotification({

    required  this.channel,

    required  this.status,

    required  this.sentUtc,
  });

      /// Bildirimin gittiği kanal
  @JsonKey(
    
    name: r'channel',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerLastNotificationChannelEnum.unknownDefaultOpenApi,
  )


  final CustomerLastNotificationChannelEnum channel;



      /// Sent = gönderildi (teslim bilgisi yok)
  @JsonKey(
    
    name: r'status',
    required: true,
    includeIfNull: false,
  unknownEnumValue: CustomerLastNotificationStatusEnum.unknownDefaultOpenApi,
  )


  final CustomerLastNotificationStatusEnum status;



      /// Gönderim anı
  @JsonKey(
    
    name: r'sentUtc',
    required: true,
    includeIfNull: false,
  )


  final DateTime sentUtc;





    @override
    bool operator ==(Object other) => identical(this, other) || other is CustomerLastNotification &&
      other.channel == channel &&
      other.status == status &&
      other.sentUtc == sentUtc;

    @override
    int get hashCode =>
        channel.hashCode +
        status.hashCode +
        sentUtc.hashCode;

  factory CustomerLastNotification.fromJson(Map<String, dynamic> json) => _$CustomerLastNotificationFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerLastNotificationToJson(this);

  @override
  String toString() {
    return toJson().toString();
  }

}

/// Bildirimin gittiği kanal
enum CustomerLastNotificationChannelEnum {
@JsonValue(r'WhatsApp')
whatsApp(r'WhatsApp'),
@JsonValue(r'Sms')
sms(r'Sms'),
@JsonValue(r'Push')
push(r'Push'),
@JsonValue(r'Email')
email(r'Email'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CustomerLastNotificationChannelEnum(this.value);

final String value;

@override
String toString() => value;
}


/// Sent = gönderildi (teslim bilgisi yok)
enum CustomerLastNotificationStatusEnum {
@JsonValue(r'Sent')
sent(r'Sent'),
@JsonValue(r'Delivered')
delivered(r'Delivered'),
@JsonValue(r'unknown_default_open_api')
unknownDefaultOpenApi(r'unknown_default_open_api');

const CustomerLastNotificationStatusEnum(this.value);

final String value;

@override
String toString() => value;
}



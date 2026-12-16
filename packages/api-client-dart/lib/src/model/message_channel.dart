//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Müşteriye veya kullanıcıya telefonla ulaşan kanal. İstemciler bilinmeyen değerde kanal adı yazmaz
enum MessageChannel {
  @JsonValue(r'WhatsApp')
  whatsApp(r'WhatsApp'),
  @JsonValue(r'Sms')
  sms(r'Sms'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MessageChannel(this.value);

  final String value;

  @override
  String toString() => value;
}

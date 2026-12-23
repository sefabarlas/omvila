//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Kontör yetersiz, Numara geçersiz, Teslim edilemedi, Sağlayıcı hatası, Diğer
enum AdminUndeliveredMessageReason {
  @JsonValue(r'InsufficientCredits')
  insufficientCredits(r'InsufficientCredits'),
  @JsonValue(r'InvalidNumber')
  invalidNumber(r'InvalidNumber'),
  @JsonValue(r'Undelivered')
  undelivered(r'Undelivered'),
  @JsonValue(r'ProviderError')
  providerError(r'ProviderError'),
  @JsonValue(r'Other')
  other(r'Other'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminUndeliveredMessageReason(this.value);

  final String value;

  @override
  String toString() => value;
}

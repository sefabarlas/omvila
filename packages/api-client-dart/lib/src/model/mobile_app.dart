//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Mobil uygulama (Customer = OMVILA müşteri uygulaması, Business = OMVILA İşletme)
enum MobileApp {
  @JsonValue(r'Customer')
  customer(r'Customer'),
  @JsonValue(r'Business')
  business(r'Business'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const MobileApp(this.value);

  final String value;

  @override
  String toString() => value;
}

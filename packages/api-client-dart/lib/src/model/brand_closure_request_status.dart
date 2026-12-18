//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Kapatma talebinin durumu (Pending → Completed / Rejected). İstemciler bilinmeyen değeri Pending gibi gösterir
enum BrandClosureRequestStatus {
  @JsonValue(r'Pending')
  pending(r'Pending'),
  @JsonValue(r'Completed')
  completed(r'Completed'),
  @JsonValue(r'Rejected')
  rejected(r'Rejected'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const BrandClosureRequestStatus(this.value);

  final String value;

  @override
  String toString() => value;
}

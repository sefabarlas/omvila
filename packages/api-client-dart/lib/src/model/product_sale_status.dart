//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Recorded = kayıtlı; PartiallyReturned = bir kısmı iade edildi; Returned = tümü iade edildi
enum ProductSaleStatus {
  @JsonValue(r'Recorded')
  recorded(r'Recorded'),
  @JsonValue(r'PartiallyReturned')
  partiallyReturned(r'PartiallyReturned'),
  @JsonValue(r'Returned')
  returned(r'Returned'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ProductSaleStatus(this.value);

  final String value;

  @override
  String toString() => value;
}

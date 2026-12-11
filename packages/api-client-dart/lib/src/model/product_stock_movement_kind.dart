//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Received = \"Stok girişi\", Sold = \"Satış\", Returned = \"İade\", Consumed = \"Salonda kullanıldı\", Damaged = \"Fire\", Counted = \"Sayım düzeltmesi\" 
enum ProductStockMovementKind {
  @JsonValue(r'Received')
  received(r'Received'),
  @JsonValue(r'Sold')
  sold(r'Sold'),
  @JsonValue(r'Returned')
  returned(r'Returned'),
  @JsonValue(r'Consumed')
  consumed(r'Consumed'),
  @JsonValue(r'Damaged')
  damaged(r'Damaged'),
  @JsonValue(r'Counted')
  counted(r'Counted'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ProductStockMovementKind(this.value);

  final String value;

  @override
  String toString() => value;
}

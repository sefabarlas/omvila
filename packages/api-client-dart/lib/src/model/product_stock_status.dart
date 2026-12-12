//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// InStock = \"Stokta\"; Low = stok eşik veya altında ve 0'dan büyük (\"Azaldı\"); Out = stok 0 veya altında (\"Tükendi\")
enum ProductStockStatus {
  @JsonValue(r'InStock')
  inStock(r'InStock'),
  @JsonValue(r'Low')
  low(r'Low'),
  @JsonValue(r'Out')
  out_(r'Out'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ProductStockStatus(this.value);

  final String value;

  @override
  String toString() => value;
}

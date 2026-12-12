//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// All = aktif ürünlerin tümü (\"Tümü\"), Low = \"Azalan\", Out = \"Tükendi\", Archived = \"Arşiv\"
enum ProductListFilter {
  @JsonValue(r'All')
  all(r'All'),
  @JsonValue(r'Low')
  low(r'Low'),
  @JsonValue(r'Out')
  out_(r'Out'),
  @JsonValue(r'Archived')
  archived(r'Archived'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const ProductListFilter(this.value);

  final String value;

  @override
  String toString() => value;
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// AllServices = her tamamlanan randevu damga verir; SelectedServices = yalnız seçili hizmetlerden birini içeren randevu
enum LoyaltyEligibleScope {
  @JsonValue(r'AllServices')
  allServices(r'AllServices'),
  @JsonValue(r'SelectedServices')
  selectedServices(r'SelectedServices'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const LoyaltyEligibleScope(this.value);

  final String value;

  @override
  String toString() => value;
}

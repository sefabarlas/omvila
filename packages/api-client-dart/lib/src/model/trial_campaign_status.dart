//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Deneme kampanyasının durumu (türetilir, saklanmaz)
enum TrialCampaignStatus {
  @JsonValue(r'Planned')
  planned(r'Planned'),
  @JsonValue(r'Active')
  active(r'Active'),
  @JsonValue(r'Ended')
  ended(r'Ended'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const TrialCampaignStatus(this.value);

  final String value;

  @override
  String toString() => value;
}

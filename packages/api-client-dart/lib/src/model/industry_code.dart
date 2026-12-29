//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// İşletme türü (kayıt ve işletme bilgileri). personal_training birebir pilates ve yogayı da kapsar. İstemciler bilinmeyen değerde tür adı yazmaz. 
enum IndustryCode {
  @JsonValue(r'barber')
  barber(r'barber'),
  @JsonValue(r'hair_salon')
  hairSalon(r'hair_salon'),
  @JsonValue(r'beauty')
  beauty(r'beauty'),
  @JsonValue(r'spa')
  spa(r'spa'),
  @JsonValue(r'nail')
  nail(r'nail'),
  @JsonValue(r'dietitian')
  dietitian(r'dietitian'),
  @JsonValue(r'tattoo')
  tattoo(r'tattoo'),
  @JsonValue(r'pet_grooming')
  petGrooming(r'pet_grooming'),
  @JsonValue(r'personal_training')
  personalTraining(r'personal_training'),
  @JsonValue(r'tutoring')
  tutoring(r'tutoring'),
  @JsonValue(r'photography')
  photography(r'photography'),
  @JsonValue(r'consulting')
  consulting(r'consulting'),
  @JsonValue(r'other')
  other(r'other'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const IndustryCode(this.value);

  final String value;

  @override
  String toString() => value;
}

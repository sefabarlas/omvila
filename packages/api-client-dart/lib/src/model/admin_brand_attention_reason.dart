//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// PastDue \"Ödeme gecikti\", CreditsDepleted \"Kontör bitti\", TrialEnding \"Deneme bitiyor\", StalledOnboarding \"Kurulum takıldı\", Inactive \"Giriş yok\", AppointmentDrop \"Randevu düştü\", MessagesFailing \"Mesaj iletilemiyor\". Eşikler sureler-ve-ayarlar.md'dedir. 
enum AdminBrandAttentionReason {
  @JsonValue(r'PastDue')
  pastDue(r'PastDue'),
  @JsonValue(r'CreditsDepleted')
  creditsDepleted(r'CreditsDepleted'),
  @JsonValue(r'TrialEnding')
  trialEnding(r'TrialEnding'),
  @JsonValue(r'StalledOnboarding')
  stalledOnboarding(r'StalledOnboarding'),
  @JsonValue(r'Inactive')
  inactive(r'Inactive'),
  @JsonValue(r'AppointmentDrop')
  appointmentDrop(r'AppointmentDrop'),
  @JsonValue(r'MessagesFailing')
  messagesFailing(r'MessagesFailing'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminBrandAttentionReason(this.value);

  final String value;

  @override
  String toString() => value;
}

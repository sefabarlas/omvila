//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Müşteri kartı \"SMS gönder\" şablonu (yalnız bilgilendirme; serbest metin yok). AppointmentReminder = randevu hatırlatma, AppointmentLink = randevu bağlantısı (/r/), DepositReminder = kapora hatırlatma (deposit.awaiting, manageRemindDeposit ile aynı). İstemciler bilinmeyen değeri göstermez
enum CustomerSmsTemplate {
  @JsonValue(r'AppointmentReminder')
  appointmentReminder(r'AppointmentReminder'),
  @JsonValue(r'AppointmentLink')
  appointmentLink(r'AppointmentLink'),
  @JsonValue(r'DepositReminder')
  depositReminder(r'DepositReminder'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CustomerSmsTemplate(this.value);

  final String value;

  @override
  String toString() => value;
}

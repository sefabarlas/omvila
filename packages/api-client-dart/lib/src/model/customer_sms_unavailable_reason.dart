//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Şablon neden seçilemiyor. NoEligibleAppointment = uygun randevu yok (yaklaşan onaylı randevu veya kapora bekleyen talep yok), DepositReminderAlreadySent = bu talep için kapora hatırlatması gönderildi, CustomerSmsUnavailable = numara yok veya \"Randevu bilgilendirme SMS'leri\" kapalı, NotPermitted = rolün izni yok (kaporada appointment.deposit.mark), SubscriptionReadOnly = salt okunur abonelik. İstemciler bilinmeyen değeri genel \"Şu an gönderilemez\" olarak gösterir
enum CustomerSmsUnavailableReason {
  @JsonValue(r'NoEligibleAppointment')
  noEligibleAppointment(r'NoEligibleAppointment'),
  @JsonValue(r'DepositReminderAlreadySent')
  depositReminderAlreadySent(r'DepositReminderAlreadySent'),
  @JsonValue(r'CustomerSmsUnavailable')
  customerSmsUnavailable(r'CustomerSmsUnavailable'),
  @JsonValue(r'NotPermitted')
  notPermitted(r'NotPermitted'),
  @JsonValue(r'SubscriptionReadOnly')
  subscriptionReadOnly(r'SubscriptionReadOnly'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const CustomerSmsUnavailableReason(this.value);

  final String value;

  @override
  String toString() => value;
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// İşletme uygulamasında bir kez gösterilen ipucu: CalendarSwipe (Takvim, kaydırarak gün geçişi), DepositConfirm (Kapora geldi mi?), Checkout (Tamamla ve ödeme al), WalkInQueue (Sıra), Waitlist (Bekleme listesi). 
enum HintKey {
  @JsonValue(r'CalendarSwipe')
  calendarSwipe(r'CalendarSwipe'),
  @JsonValue(r'DepositConfirm')
  depositConfirm(r'DepositConfirm'),
  @JsonValue(r'Checkout')
  checkout(r'Checkout'),
  @JsonValue(r'WalkInQueue')
  walkInQueue(r'WalkInQueue'),
  @JsonValue(r'Waitlist')
  waitlist(r'Waitlist'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const HintKey(this.value);

  final String value;

  @override
  String toString() => value;
}

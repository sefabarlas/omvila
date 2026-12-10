//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Active = kullanılabilir; Redeemed = bakiye bitti (\"Kullanıldı\"); Expired = son günü geçti (\"Süresi doldu\"); Cancelled = \"İptal\"
enum GiftVoucherStatus {
  @JsonValue(r'Active')
  active(r'Active'),
  @JsonValue(r'Redeemed')
  redeemed(r'Redeemed'),
  @JsonValue(r'Expired')
  expired(r'Expired'),
  @JsonValue(r'Cancelled')
  cancelled(r'Cancelled'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const GiftVoucherStatus(this.value);

  final String value;

  @override
  String toString() => value;
}

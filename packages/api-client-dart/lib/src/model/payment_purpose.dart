//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Tahsilatın hedefi (PaymentAllocation.TargetType). GiftVoucher = hediye çeki satışı (C4), ProductSale = randevusuz ürün satışı (C3). \"Tamamla ve ödeme al\"da ürün satılırsa ödeme randevuya ve ürün satışına birlikte tahsis edilir; o satırda purpose = Appointment ve productSaleId doludur 
enum PaymentPurpose {
  @JsonValue(r'Appointment')
  appointment(r'Appointment'),
  @JsonValue(r'CustomerPackage')
  customerPackage(r'CustomerPackage'),
  @JsonValue(r'GiftVoucher')
  giftVoucher(r'GiftVoucher'),
  @JsonValue(r'ProductSale')
  productSale(r'ProductSale'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const PaymentPurpose(this.value);

  final String value;

  @override
  String toString() => value;
}

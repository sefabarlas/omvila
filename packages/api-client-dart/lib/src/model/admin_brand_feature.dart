//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:json_annotation/json_annotation.dart';

/// Kapora havalesi, Kasa, Paketler, Sadakat kartı, Hediye çeki, Ürün satışı, İşletme uygulaması
enum AdminBrandFeature {
  @JsonValue(r'Deposit')
  deposit(r'Deposit'),
  @JsonValue(r'CashRegister')
  cashRegister(r'CashRegister'),
  @JsonValue(r'Packages')
  packages(r'Packages'),
  @JsonValue(r'LoyaltyCard')
  loyaltyCard(r'LoyaltyCard'),
  @JsonValue(r'GiftVouchers')
  giftVouchers(r'GiftVouchers'),
  @JsonValue(r'ProductSales')
  productSales(r'ProductSales'),
  @JsonValue(r'BusinessApp')
  businessApp(r'BusinessApp'),
  @JsonValue(r'unknown_default_open_api')
  unknownDefaultOpenApi(r'unknown_default_open_api');

  const AdminBrandFeature(this.value);

  final String value;

  @override
  String toString() => value;
}

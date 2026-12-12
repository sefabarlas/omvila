import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';
import 'package:omvila_ui/omvila_ui.dart';

// Kasa satırlarının metinleri; salon panelindeki
// web/salon-panel/src/features/cash/cash-view.ts ile aynı kurallar.

/// Yöntem rozeti ("Kart" salonun kendi POS'u; uygulama ödeme almaz).
String paymentMethodLabel(PaymentMethod m) => switch (m) {
  PaymentMethod.cash => 'Nakit',
  PaymentMethod.card => 'Kart',
  PaymentMethod.transfer => 'Havale',
  PaymentMethod.packageRedemption => 'Paketten',
  PaymentMethod.loyaltyReward => 'Hediye',
  PaymentMethod.giftVoucher => 'Hediye çeki',
  PaymentMethod.unknownDefaultOpenApi => 'Diğer',
};

/// Hizmet adları cümle içinde: "Boya ve fön", "Saç kesimi, fön ve maske".
String serviceList(List<String> names) {
  if (names.isEmpty) {
    return '';
  }

  final words = [names.first, for (final n in names.skip(1)) _lower(n)];
  if (words.length == 1) {
    return words.first;
  }

  return '${words.sublist(0, words.length - 1).join(', ')} ve ${words.last}';
}

/// Kalem: kapora → "Kapora · 14:30 randevusu"; randevu → "Boya ve fön"
/// (kaporadan sonra kalansa "· kalan"); paket → "Fön paketi · 5 seans";
/// çek satışı → "Hediye çeki satışı · 7K4M-Q2PX".
String paymentItemLabel(PaymentView p, String timeZone) {
  if (p.purpose == PaymentPurpose.giftVoucher) {
    final code = p.giftVoucherCode;
    return code == null ? 'Hediye çeki satışı' : 'Hediye çeki satışı · $code';
  }

  if (p.purpose == PaymentPurpose.customerPackage) {
    final count = p.packageSessionCount;
    return [
      p.packageName ?? 'Paket',
      if (count != null && count > 0) '$count seans',
    ].join(' · ');
  }

  if (p.purpose == PaymentPurpose.productSale) {
    return p.productSummary ?? 'Ürün satışı';
  }

  if (p.isDeposit) {
    final start = p.appointmentStartUtc;
    return start == null
        ? 'Kapora'
        : 'Kapora · ${formatTime(start, timeZone)} randevusu';
  }

  final services = serviceList(p.serviceNames ?? const []);
  final label = services.isEmpty ? 'Randevu' : services;
  return (p.isBalanceAfterDeposit ?? false) ? '$label · kalan' : label;
}

/// Fark: "−50 ₺", "+20 ₺", "0 ₺" (Money eksi taşımaz).
String differenceLabel(int differenceMinor, MoneyCurrencyEnum currency) {
  final amount = money(
    Money(amountMinor: differenceMinor.abs(), currency: currency),
  );
  return differenceMinor < 0
      ? '−$amount'
      : differenceMinor > 0
      ? '+$amount'
      : amount;
}

/// Türkçe küçük harf ("I" → "ı", "İ" → "i").
String _lower(String s) =>
    s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();

/// Fark rengi: eksik hata, fazla başarı, yoksa varsayılan.
Color? differenceColor(BuildContext context, int differenceMinor) {
  final r = context.omvilaRenkler;
  return differenceMinor < 0
      ? r.hata
      : differenceMinor > 0
      ? r.basari
      : null;
}

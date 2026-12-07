import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Kapora iste" önerisi (B4, acik-sorular.md T-161 (2)): seçilen hizmetin
/// kapora ayarı; tutar aynen, yüzde fiyattan liraya yuvarlanır (sunucudaki
/// DepositResolver ve salon paneliyle aynı). "Hiç isteme" ve ayarsız hizmet
/// katkı vermez; marka politikası aranmaz (salon istemiştir).
int suggestedDepositMinor(Iterable<Service> services) {
  var sum = 0;
  for (final service in services) {
    final rule = service.deposit;
    if (rule.mode == DepositRuleModeEnum.never) {
      continue;
    }

    final amount = rule.amount;
    final percent = rule.percent;
    if (amount != null) {
      sum += amount.amountMinor;
    } else if (percent != null) {
      sum +=
          (service.price.amountMinor * percent / 100 / _minorPerLira).round() *
          _minorPerLira;
    }
  }

  return sum;
}

const _minorPerLira = 100;

/// Kapora istenemiyorsa nedeni (anahtar pasif, altında yazar); istenebiliyorsa
/// null. Sıra ve metinler salon paneliyle aynıdır (T-161 (1)).
String? depositUnavailableReason({
  required bool depositAvailable,
  required bool walkIn,
  required bool repeating,
  required bool hasPhone,
}) {
  if (!depositAvailable) {
    return 'Kapora istenemiyor · IBAN tanımlı değil';
  }

  if (walkIn) {
    return 'Kapıdan gelen randevuda kapora istenmez.';
  }

  if (repeating) {
    return 'Tekrarlayan randevuda kapora istenmez.';
  }

  return hasPhone ? null : 'Müşterinin telefonu kayıtlı değil.';
}

/// Girilen tutarın kuruşu (`minor`) veya alan hatası (`error`): 0'dan büyük,
/// randevu toplamını aşmaz.
({int? minor, String? error}) parseDepositAmount(String text, int totalMinor) {
  final minor = parseMoneyInput(text);
  if (minor == null || minor <= 0) {
    return (minor: null, error: 'Kapora tutarını girin.');
  }

  return minor > totalMinor
      ? (minor: null, error: 'Kapora randevu tutarını geçemez.')
      : (minor: minor, error: null);
}

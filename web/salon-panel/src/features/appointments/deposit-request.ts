import type { components } from '@omvila/api-client-ts';
import { parseMoneyInput } from '@omvila/ui-web/format';
import type { PanelChannel } from './labels';

type Service = Pick<components['schemas']['Service'], 'price' | 'deposit'>;

const minorPerLira = 100;

/**
 * "Kapora iste" önerisi (B4, acik-sorular.md T-161): seçilen hizmetlerin kapora ayarı; tutar aynen, yüzde fiyattan liraya
 * yuvarlanır (sunucudaki DepositResolver.ResolveRequested ile aynı). "Hiç isteme" ve ayarsız hizmet katkı vermez; marka
 * politikası aranmaz (salon istemiştir).
 */
export function suggestedDepositMinor(services: readonly Service[]): number {
  return services.reduce((sum, service) => {
    const rule = service.deposit;
    if (rule.mode === 'Never') {
      return sum;
    }

    if (rule.amount) {
      return sum + rule.amount.amountMinor;
    }

    return rule.percent === undefined
      ? sum
      : sum +
          Math.round((service.price.amountMinor * rule.percent) / 100 / minorPerLira) *
            minorPerLira;
  }, 0);
}

/** Kapora istenemiyorsa nedeni (anahtar pasif ve açıklamada yazar); istenebiliyorsa null. */
export function depositUnavailableReason(input: {
  depositAvailable: boolean;
  hasPhone: boolean;
  channel: PanelChannel;
  repeating: boolean;
}): string | null {
  if (!input.depositAvailable) {
    return 'Kapora istenemiyor · IBAN tanımlı değil';
  }

  if (input.channel === 'WalkIn') {
    return 'Kapıdan gelen randevuda kapora istenmez.';
  }

  if (input.repeating) {
    return 'Tekrarlayan randevuda kapora istenmez.';
  }

  return input.hasPhone ? null : 'Müşterinin telefonu kayıtlı değil.';
}

/** Girilen tutarın kuruşu veya alan hatası (0'dan büyük, randevu toplamını aşmaz). */
export function parseDepositAmount(
  text: string,
  totalMinor: number,
): { minor: number } | { error: string } {
  const minor = parseMoneyInput(text);
  if (minor === null || minor <= 0) {
    return { error: 'Kapora tutarını girin.' };
  }

  return minor > totalMinor ? { error: 'Kapora randevu tutarını geçemez.' } : { minor };
}

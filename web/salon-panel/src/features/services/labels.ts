import { formatMoney } from '@omvila/ui-web/format';
import type { DepositRule, Service } from './api';

/** "450 ₺"; "En az" gösterimde "1.800 ₺'den". */
export function formatServicePrice(service: Pick<Service, 'price' | 'priceDisplay'>): string {
  const amount = formatMoney(service.price);
  return service.priceDisplay === 'StartingFrom' ? `${amount}'den` : amount;
}

/**
 * Kapora kolonu: "Yok", "Genel ayar", "Her zaman · 300 ₺", "Her zaman · %30". IBAN yoksa kapora istenemez, "Yok".
 */
export function depositLabel(deposit: DepositRule, depositAvailable: boolean): string {
  if (!depositAvailable || deposit.mode === 'Never') {
    return 'Yok';
  }

  if (deposit.mode === 'Inherit') {
    return 'Genel ayar';
  }

  if (deposit.amount) {
    return `Her zaman · ${formatMoney(deposit.amount)}`;
  }

  return deposit.percent !== undefined ? `Her zaman · %${String(deposit.percent)}` : 'Her zaman';
}

const shownTemplates = 4;

/**
 * Hazır liste ipucu (salon-paneli/HizmetlerBos): "Kesim, fön, boya, röfle… 18 hizmet; fiyatları siz girersiniz." Adlar
 * şablon listesinin ilk dördü; hepsi sığarsa "Saç kesimi, fön ve boya: 3 hizmet; …".
 */
export function templateTeaser(templates: readonly { name: string }[]): string {
  const tail = `${String(templates.length)} hizmet; fiyatları siz girersiniz.`;
  const shown = templates
    .slice(0, shownTemplates)
    .map((t, i) =>
      i === 0 ? t.name : t.name.charAt(0).toLocaleLowerCase('tr-TR') + t.name.slice(1),
    );
  const first = shown[0];
  if (first === undefined) {
    return tail;
  }

  if (templates.length > shown.length) {
    return `${shown.join(', ')}… ${tail}`;
  }

  const list =
    shown.length === 1 ? first : `${shown.slice(0, -1).join(', ')} ve ${shown.at(-1) ?? ''}`;
  return `${list}: ${tail}`;
}

/**
 * Hizmetin onay seçenekleri (salon-paneli/HizmetEkle): "Genel ayara uy (onaysız)"; markanın onay ayarı
 * (BrandSettings.requiresApproval) okunamazsa parantezsiz.
 */
export function approvalOptions(brandRequiresApproval: boolean | undefined) {
  const inherit =
    brandRequiresApproval === undefined
      ? 'Genel ayara uy'
      : `Genel ayara uy (${brandRequiresApproval ? 'onaylı' : 'onaysız'})`;
  return [
    { value: 'inherit', label: inherit },
    { value: 'yes', label: 'Onay gereksin' },
    { value: 'no', label: 'Onaysız' },
  ];
}

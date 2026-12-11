import type { BadgeTone } from '@omvila/ui-web/panel';
import { daysBetween } from '@omvila/ui-web/time';
import type { GiftVoucherFilter, GiftVoucherStatus } from './api';

// Hediye çeki değerleri panele gelmediği için tek yerde (sureler-ve-ayarlar.md § Hediye çeki; sunucu PlatformDefaults).

/** `GiftVoucherMinAmountMinor` / `GiftVoucherMaxAmountMinor`: 50 ₺ – 50.000 ₺, tam lira. */
export const minAmountMinor = 5_000;
export const maxAmountMinor = 5_000_000;

/** `GiftVoucherValidityOptionsDays` ve `GiftVoucherDefaultValidityDays` (365). */
export const validityOptions: readonly { days: number; label: string }[] = [
  { days: 180, label: '6 ay' },
  { days: 365, label: '1 yıl' },
  { days: 730, label: '2 yıl' },
];
export const defaultValidityDays = 365;

/** `GiftVoucherExpiringSoonDays`: "Süresi yaklaşan" bloğu ve tabloda son günün uyarı rengi. */
export const expiringSoonDays = 30;

/** Durum süzgeci (varsayılan Aktif). */
export const giftVoucherFilters: readonly { value: GiftVoucherFilter; label: string }[] = [
  { value: 'Active', label: 'Aktif' },
  { value: 'Redeemed', label: 'Kullanıldı' },
  { value: 'Expired', label: 'Süresi doldu' },
  { value: 'Cancelled', label: 'İptal' },
  { value: 'All', label: 'Tümü' },
];

export function giftVoucherStatusBadge(status: GiftVoucherStatus): {
  label: string;
  tone: BadgeTone;
} {
  switch (status) {
    case 'Active':
      return { label: 'Aktif', tone: 'marka' };
    case 'Redeemed':
      return { label: 'Kullanıldı', tone: 'notr' };
    case 'Expired':
      return { label: 'Süresi doldu', tone: 'notr' };
    default:
      return { label: 'İptal', tone: 'uyari' };
  }
}

/** Liste altı: "6 aktif çek gösteriliyor"; diğer süzgeçlerde "12 çek gösteriliyor". */
export function shownLabel(count: number, filter: GiftVoucherFilter): string {
  return `${String(count)} ${filter === 'Active' ? 'aktif ' : ''}çek gösteriliyor`;
}

/** Arama kutusu: tire ve boşluk dışındaki harf ve rakamlar, büyük harf (sunucu da aynı biçimde arar). */
export function codeQuery(text: string): string {
  return text.replace(/[^0-9a-z]/gi, '').toLocaleUpperCase('en');
}

/** Kod son günü yakın mı: Aktif ve son gün bugünden itibaren `expiringSoonDays` içinde. */
export function isExpiringSoon(status: GiftVoucherStatus, expiresOn: string, today: string) {
  if (status !== 'Active') {
    return false;
  }

  const days = daysBetween(today, expiresOn);
  return days >= 0 && days <= expiringSoonDays;
}

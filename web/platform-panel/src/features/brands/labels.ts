import type { components } from '@omvila/api-client-ts';
import { formatCount, formatDate, formatTime } from '@omvila/ui-web/format';
import type { BadgeTone } from '@omvila/ui-web/panel';
import { toBranchDate } from '@omvila/ui-web/time';
import { platformTimeZone } from '@/app/config';

type Schemas = components['schemas'];
export type BrandListItem = Schemas['AdminBrandListItem'];
export type BrandDetail = Schemas['AdminBrandDetail'];
export type CreditTransaction = Schemas['AdminCreditTransaction'];
export type AttentionBrand = Schemas['AdminAttentionBrand'];
export type BrandSession = Schemas['AdminBrandSession'];
export type BrandDevice = Schemas['AdminBrandDevice'];
export type IndustryCode = Schemas['IndustryCode'];
export type SubscriptionStatus = Schemas['SubscriptionStatus'];

/** PMarkalar filtre çipleri (sözleşme: filter). */
export const brandFilters = [
  { value: 'All', label: 'Tümü' },
  { value: 'NeedsAttention', label: 'Dikkat isteyen' },
  { value: 'Trialing', label: 'Denemede' },
  { value: 'PastDue', label: 'Ödeme gecikti' },
  { value: 'ReadOnly', label: 'Salt okunur' },
  { value: 'DepositEnabled', label: 'Kapora açık' },
] as const;
export type BrandFilter = (typeof brandFilters)[number]['value'];

/** PMarkaDetay sekmeleri (URL: ?sekme=). */
export const brandTabs = [
  { value: 'ozet', label: 'Özet' },
  { value: 'kullanim', label: 'Kullanım' },
  { value: 'etkinlik', label: 'Etkinlik' },
  { value: 'fatura', label: 'Abonelik ve fatura' },
  { value: 'kontor', label: 'Kontör' },
  { value: 'odemeler', label: 'Ödemeler' },
  { value: 'denetim', label: 'Denetim kaydı' },
] as const;
export type BrandTab = (typeof brandTabs)[number]['value'];

// Platform listelerinde kısa adlar (PMarkalar: "Kuaför · İstanbul", "Güzellik · İstanbul").
const industryLabels: Record<IndustryCode, string> = {
  hair_salon: 'Kuaför',
  barber: 'Berber',
  beauty: 'Güzellik',
  nail: 'Tırnak',
  spa: 'Spa',
  dietitian: 'Diyetisyen',
  tattoo: 'Dövme ve piercing',
  pet_grooming: 'Pet kuaförü',
  personal_training: 'Kişisel antrenör',
  tutoring: 'Özel ders',
  photography: 'Fotoğraf stüdyosu',
  consulting: 'Danışmanlık ve koçluk',
  other: 'Diğer',
};

/** "Kuaför · İstanbul" (il yoksa yalnız tür). */
export function brandSubtitle(industryCode: IndustryCode, city: string | null): string {
  return [industryLabels[industryCode], city].filter(Boolean).join(' · ');
}

export const subscriptionLabels: Record<SubscriptionStatus, string> = {
  Trialing: 'Deneme',
  Active: 'Aktif',
  PastDue: 'Ödeme gecikti',
  ReadOnly: 'Salt okunur',
  Cancelled: 'İptal edildi',
};

const subscriptionTones: Record<SubscriptionStatus, BadgeTone> = {
  Trialing: 'notr',
  Active: 'marka',
  PastDue: 'uyari',
  ReadOnly: 'hata',
  Cancelled: 'notr',
};

/** Markalar tablosu "Durum": askıdaki marka abonelikten önce gelir; denemede kalan gün yazılır. */
export function brandStatusBadge(brand: BrandListItem): { label: string; tone: BadgeTone } {
  if (brand.brandStatus === 'Suspended') {
    return { label: 'Askıda', tone: 'hata' };
  }

  if (brand.brandStatus === 'Archived') {
    return { label: 'Arşivde', tone: 'notr' };
  }

  const status = brand.subscriptionStatus;
  const label =
    status === 'Trialing' && brand.trialDaysLeft !== null
      ? `Deneme · ${String(brand.trialDaysLeft)} gün`
      : subscriptionLabels[status];
  return { label, tone: subscriptionTones[status] };
}

/** "Dikkat isteyen markalar" nedeni. */
export function attentionBadge(brand: AttentionBrand): { label: string; tone: BadgeTone } {
  switch (brand.reason) {
    case 'PastDue':
      return {
        label:
          brand.pastDueDays === null
            ? 'Ödeme gecikti'
            : `Ödeme gecikti · ${String(brand.pastDueDays)} gün`,
        tone: 'uyari',
      };
    case 'CreditsDepleted':
      return { label: 'Kontör bitti', tone: 'hata' };
    case 'TrialEnding':
      return {
        label:
          brand.trialDaysLeft === null ? 'Deneme' : `Deneme · ${String(brand.trialDaysLeft)} gün`,
        tone: 'notr',
      };
  }
}

/** Kontör hareketi adı ("Paket satın alındı · 1.000 SMS", "Deneme hediyesi"). */
export function creditTransactionLabel(tx: CreditTransaction): string {
  switch (tx.type) {
    case 'Purchase':
      return `Paket satın alındı · ${formatCount(tx.credits)} SMS`;
    case 'Usage':
      return 'SMS gönderimi (günlük)';
    case 'TrialGift':
      return 'Deneme hediyesi';
    case 'Grant': {
      const kind = tx.credits < 0 ? 'Platform düzeltmesi' : 'Platform eklemesi';
      return tx.note ? `${kind} · ${tx.note}` : kind;
    }
    case 'Refund':
      return 'İade';
  }
}

/** "+1.000", "−46" (eksi işareti tipografik). */
export function signedCount(value: number): string {
  return value > 0 ? `+${formatCount(value)}` : value < 0 ? `−${formatCount(-value)}` : '0';
}

/** "Bu ay randevu": sıfır gerçek değerdir; veri yoksa çizgi (sahte sayı yok). */
export function countOrDash(value: number | null | undefined): string {
  return value === null || value === undefined ? '—' : formatCount(value);
}

/** "20 Kas 09:12" (platformun saat dilimi). */
export function shortDateTime(utc: string): string {
  const day = formatDate(toBranchDate(new Date(utc), platformTimeZone), 'dayMonthShort');
  return `${day} ${formatTime(utc, platformTimeZone)}`;
}

/** "Son giriş": "Bugün 09:12 · Defne Kaya", "16 Kas 22:36 · Defne Kaya"; giriş yoksa çizgi. */
export function lastSignInText(lastSignIn: BrandDetail['lastSignIn'], today: string): string {
  if (!lastSignIn) {
    return '—';
  }

  const { signedInUtc, fullName } = lastSignIn;
  const isToday = toBranchDate(new Date(signedInUtc), platformTimeZone) === today;
  const when = isToday
    ? `Bugün ${formatTime(signedInUtc, platformTimeZone)}`
    : shortDateTime(signedInUtc);
  return `${when} · ${fullName}`;
}

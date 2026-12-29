import { formatCount, formatDate, formatMoney } from '@omvila/ui-web/format';
import type { BadgeTone } from '@omvila/ui-web/panel';
import type { SubscriptionDetail, SubscriptionInvoice, SubscriptionPlan } from './api';

// Abonelik ekranı metinleri (salon-paneli/AyarlarAbonelik). Fatura durumu sözleşme enum'undan.
export const invoiceStatus: Record<
  SubscriptionInvoice['status'],
  { label: string; tone: BadgeTone }
> = {
  Paid: { label: 'Ödendi', tone: 'basari' },
  Issued: { label: 'Kesildi', tone: 'bilgi' },
  Failed: { label: 'Başarısız', tone: 'hata' },
  Void: { label: 'İptal', tone: 'notr' },
};

export const cycle: Record<SubscriptionDetail['billingCycle'], string> = {
  Monthly: 'aylık',
  Yearly: 'yıllık',
};

const statusWord: Record<SubscriptionDetail['status'], string> = {
  Trialing: 'deneme',
  Active: 'etkin',
  PastDue: 'ödeme gecikti',
  ReadOnly: 'salt okunur',
  Cancelled: 'iptal',
};

/** Salon planını seçmedi (T-192): plan yalnız deneme planıdır, adı yazılmaz. */
export function planMissing(detail: Pick<SubscriptionDetail, 'planSelected'>): boolean {
  return detail.planSelected === false;
}

/** PLAN kartı alt satırı: "aylık · deneme"; plan seçilmediyse yalnız durum. */
export function planDetail(
  detail: Pick<SubscriptionDetail, 'billingCycle' | 'status' | 'planSelected'>,
): string {
  if (planMissing(detail)) {
    return statusWord[detail.status];
  }

  return `${cycle[detail.billingCycle]} · ${statusWord[detail.status]}`;
}

/** ŞUBE kartı alt satırı: "1 dahil + 1 ek şube"; dahil sayısı boşsa sınırsızdır. */
export function branchDetail(branches: SubscriptionDetail['branches']): string {
  if (branches.included === null) {
    return 'sınırsız şube';
  }

  const included = `${String(branches.included)} dahil`;
  return branches.extra > 0 ? `${included} + ${String(branches.extra)} ek şube` : included;
}

/** PERSONEL kartı alt satırı: sınır tanımlı değilse yazılmaz (S-14; uydurma sınır yok). */
export function staffDetail(staff: SubscriptionDetail['staff']): string | undefined {
  return staff.limit === null ? undefined : `${String(staff.limit)} kişiye kadar dahil`;
}

/** PlanSec alt satırı: "10 personele kadar · 1 şube", "Personel sınırı yok · 2 şube dahil, ek şube ayda 990 ₺". */
export function planLimits(plan: SubscriptionPlan): string {
  const staff =
    plan.staffLimit === null
      ? 'Personel sınırı yok'
      : plan.staffLimit === 1
        ? '1 personel'
        : `${formatCount(plan.staffLimit)} personele kadar`;
  const branches =
    plan.includedBranchCount === null
      ? 'Şube sınırı yok'
      : plan.extraBranchPrice
        ? `${formatCount(plan.includedBranchCount)} şube dahil, ek şube ayda ${formatMoney(plan.extraBranchPrice)}`
        : `${formatCount(plan.includedBranchCount)} şube`;
  return `${staff} · ${branches}`;
}

/** Plan neden seçilemez (sınır aşımı; T-192): "5 personeliniz var; bu plan 1 personele kadar." */
export function planLimitReason(
  plan: SubscriptionPlan,
  counts: { staff: number; branches: number },
): string | null {
  const reasons = [
    plan.staffLimitExceeded && plan.staffLimit !== null
      ? `${formatCount(counts.staff)} personeliniz var; bu plan ${formatCount(plan.staffLimit)} personele kadar.`
      : null,
    plan.branchLimitExceeded && plan.includedBranchCount !== null
      ? `${formatCount(counts.branches)} şubeniz var; bu plan ${formatCount(plan.includedBranchCount)} şubeye kadar.`
      : null,
  ].filter((reason) => reason !== null);
  return reasons.length > 0 ? reasons.join(' ') : null;
}

/** Fatura dönemi: tam takvim ayıysa "Ekim 2026", değilse "1 Kas – 30 Kas 2026". */
export function invoicePeriod(invoice: Pick<SubscriptionInvoice, 'periodStart' | 'periodEnd'>) {
  const sameMonth = invoice.periodStart.slice(0, 7) === invoice.periodEnd.slice(0, 7);
  if (sameMonth && invoice.periodStart.endsWith('-01')) {
    return formatDate(invoice.periodStart, 'monthYear');
  }

  return `${formatDate(invoice.periodStart, 'dayMonthShort')} – ${formatDate(invoice.periodEnd, 'dayMonthShort')} ${invoice.periodEnd.slice(0, 4)}`;
}

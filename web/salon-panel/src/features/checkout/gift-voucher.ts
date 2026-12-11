import { formatMoney } from '@omvila/ui-web/format';
import type { GiftVoucherSummary } from '@/features/gift-vouchers/api';
import { codeQuery } from '@/features/gift-vouchers/labels';
import type { PaymentRow } from './checkout';

// "Hediye çeki" ödeme satırı (salon-paneli/OdemeAlHediyeCeki, C4). Sunucu aynı kuralı aynı işlemde denetler
// (409 gift_voucher_unavailable): çek Active, son günü geçmemiş, tutar bakiyeyi aşmıyor, aynı çek bir kez.

/** Bir randevuda en çok bu kadar çek (`MaxGiftVoucherRedemptions`; sözleşme giftVoucherRedemptions maxItems 2). */
export const maxGiftVoucherRows = 2;

/** Kod tam mı: tiresiz 8 karakter (aramaya hazır). */
export function lookupCode(text: string): string | null {
  const code = codeQuery(text);
  return code.length === 8 ? code : null;
}

/** Çek bu randevuda kullanılabilir mi; değilse nedeni. */
export function voucherProblem(voucher: GiftVoucherSummary, today: string): string | null {
  switch (voucher.status) {
    case 'Redeemed':
      return 'Bu çekin bakiyesi bitti.';
    case 'Expired':
      return 'Bu çekin süresi doldu.';
    case 'Cancelled':
      return 'Bu çek iptal edildi.';
    default:
      return voucher.expiresOn < today ? 'Bu çekin süresi doldu.' : null;
  }
}

/** Satırın önerilen tutarı: min(bakiye, alınacaktan diğer satırlar düşülünce kalan). */
export function suggestedMinor(
  voucher: GiftVoucherSummary,
  otherRowsMinor: number,
  dueMinor: number,
) {
  return Math.max(0, Math.min(voucher.balance.amountMinor, dueMinor - otherRowsMinor));
}

/**
 * Çek satırlarının hataları (satır sırasıyla): kod eksik veya bulunamadı, çek kullanılamaz, tutar bakiyeyi aşıyor,
 * aynı çek iki satırda. Çek dışı satırlar undefined.
 */
export function voucherRowErrors(
  rows: readonly PaymentRow[],
  amounts: readonly (number | null)[],
  today: string,
): (string | undefined)[] {
  const seen = new Set<string>();
  return rows.map((row, i) => {
    if (row.method !== 'GiftVoucher') {
      return undefined;
    }

    const voucher = row.voucher;
    if (!voucher) {
      return 'Çek kodunu girin, ör. 7K4M-Q2PX.';
    }

    const problem = voucherProblem(voucher, today);
    if (problem) {
      return problem;
    }

    if (seen.has(voucher.id)) {
      return 'Aynı çek iki kez yazılamaz.';
    }

    seen.add(voucher.id);
    const minor = amounts[i] ?? 0;
    return minor > voucher.balance.amountMinor
      ? `Tutar çekin bakiyesini (${formatMoney(voucher.balance)}) aşıyor.`
      : undefined;
  });
}

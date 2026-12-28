import { describe, expect, it } from 'vitest';
import {
  annualGiftMonths,
  branchText,
  cheapestPackages,
  estimateSms,
  messagesPerAppointment,
  packageText,
  periodPriceMinor,
  planBullets,
  priceText,
  pricing,
  staffCell,
  staffText,
  trialEndAnswer,
  trialText,
  withDative,
  withVat,
} from './pricing';
import type { Plan, Pricing } from './pricing';
import { site } from './site';

const base: Pricing = { ...pricing, trialDays: 30, pastDueGraceDays: 5 };

function plan(code: string): Plan {
  const found = pricing.plans.find((p) => p.code === code);
  if (!found) throw new Error(code);
  return found;
}

describe('pricing.json', () => {
  it('üç plan, tek önerilen ve üç kontör paketi tanımlar', () => {
    expect(pricing.plans.map((p) => p.code)).toEqual(['solo', 'salon', 'salon_plus']);
    expect(pricing.plans.filter((p) => p.recommended)).toHaveLength(1);
    expect(pricing.creditPackages.map((pack) => pack.credits)).toEqual([1000, 5000, 20000]);
  });

  it('karar günlüğündeki fiyatlar: KDV hariç, yıllık 10 ay bedeli, KDV %20 (2 Aralık 2026)', () => {
    expect(pricing.plans.map((p) => p.monthlyPriceMinor)).toEqual([54900, 129000, 249000]);
    expect(pricing.vatNote).toBe('KDV hariç');
    expect(pricing.annualMonthsCharged).toBe(10);
    expect(pricing.vatRatePercent).toBe(20);
    expect(pricing.trialCredits).toBe(200);
  });

  it('köşeli parantezli yer tutucu içermez', () => {
    expect(JSON.stringify(pricing)).not.toMatch(/\[[A-ZÇĞİÖŞÜ ]+\]/);
  });
});

describe('fiyat hesapları', () => {
  it('yıllık tutar annualMonthsCharged ay bedeli; hediye ay 12 eksiği', () => {
    expect(periodPriceMinor(plan('salon'), 'monthly')).toBe(129000);
    expect(periodPriceMinor(plan('salon'), 'yearly')).toBe(1290000);
    expect(periodPriceMinor({ ...plan('salon'), monthlyPriceMinor: null }, 'yearly')).toBeNull();
    expect(annualGiftMonths()).toBe(2);
  });

  it('KDV dahil tutar yuvarlanır', () => {
    expect(withVat(54900)).toBe(65880);
    expect(priceText(withVat(54900))).toMatch(/^658,80\s₺$/);
    expect(withVat(34900, { ...pricing, vatRatePercent: 10 })).toBe(38390);
  });

  it('fiyat yoksa null, varsa kuruştan biçimlenir', () => {
    expect(priceText(null)).toBeNull();
    expect(priceText(149900)).toMatch(/^1\.499\s₺$/);
  });
});

describe('plan metinleri', () => {
  it('personel ve şube sınırı plandan', () => {
    expect(staffText(plan('solo'))).toBe('1 personel');
    expect(staffText(plan('salon'))).toBe('10 personele kadar');
    expect(staffText(plan('salon_plus'))).toBe('Sınırsız personel');
    expect(branchText(plan('solo'))).toBe('1 şube');
    expect(branchText(plan('salon_plus'))).toMatch(/^2 şube dahil, ek şube 990\s₺\/ay$/);
    expect(planBullets(plan('salon'))).toEqual([
      '10 personele kadar',
      '1 şube',
      'Ekip takvimi ve OMVILA İşletme',
      'Prim raporu',
    ]);
  });

  it('karşılaştırma hücresinde sayıya doğru yönelme eki', () => {
    expect(staffCell(plan('salon'))).toBe('10’a kadar');
    expect(staffCell(plan('solo'))).toBe('1');
    expect(staffCell(plan('salon_plus'))).toBe('Sınırsız');
    expect([5, 6, 9, 20, 30, 50, 100].map(withDative)).toEqual([
      '5’e',
      '6’ya',
      '9’a',
      '20’ye',
      '30’a',
      '50’ye',
      '100’e',
    ]);
  });

  it('deneme süresi ve ödeme gecikmesi yapılandırmadan', () => {
    expect(trialText(base)).toBe('30 gün ücretsiz');
    expect(trialEndAnswer(base)).toContain('5 gün hatırlatma');
  });

  it('deneme cevabı salt okunur süresini söyler, süresiz saklama vaat etmez', () => {
    const answer = trialEndAnswer(base);
    expect(answer).toContain(`${String(site.readOnlyToCancelledDays)} gün salt okunur`);
    expect(answer).toContain('abonelik iptal edilir');
    expect(answer).not.toContain('silinmez');
  });

  it('kartla ödeme kapalıyken yalnız havale anılır (T-06)', () => {
    expect(trialEndAnswer({ ...base, cardPaymentEnabled: false })).toMatch(/^Plan seçip havaleyle/);
    expect(trialEndAnswer({ ...base, cardPaymentEnabled: true })).toMatch(
      /^Plan seçip kartla ya da havaleyle/,
    );
  });
});

describe('SMS hesaplayıcısı', () => {
  it('randevu başına mesaj: onay + her hatırlatma', () => {
    expect(messagesPerAppointment([1440, 120])).toBe(3);
    expect(messagesPerAppointment([1440])).toBe(2);
  });

  it('300 randevu, uygulama yok, kapora kapalı: 900 SMS, 1.000’lik paket', () => {
    const { sms, choice } = estimateSms(300, 0, false, pricing, [1440, 120]);
    expect(sms).toBe(900);
    expect(choice?.priceMinor).toBe(34900);
    expect(choice && packageText(choice)).toBe('1.000’lik paket yeterli');
  });

  it('uygulama oranı onay ve hatırlatmayı düşürür; kapora mesajları her zaman SMS', () => {
    expect(estimateSms(300, 50, false, pricing, [1440, 120]).sms).toBe(450);
    expect(estimateSms(300, 50, true, pricing, [1440, 120]).sms).toBe(510);
  });

  it('en ucuz bileşim seçilir', () => {
    // 4.000 kontör: 4 × 1.000 = 1.396 ₺, 1 × 5.000 = 1.490 ₺
    expect(cheapestPackages(4000)?.priceMinor).toBe(139600);
    // 4.500 kontör: 5 × 1.000 = 1.745 ₺ yerine 1 × 5.000 = 1.490 ₺
    const choice = cheapestPackages(4500);
    expect(choice?.priceMinor).toBe(149000);
    expect(choice && packageText(choice)).toBe('5.000’lik paket yeterli');
    const big = cheapestPackages(6000);
    expect(big && packageText(big)).toBe('1 × 5.000 + 1 × 1.000 paket');
  });

  it('fiyatı olmayan paket hesaba girmez', () => {
    const data: Pricing = {
      ...pricing,
      creditPackages: pricing.creditPackages.map((p) => ({ ...p, priceMinor: null })),
    };
    expect(cheapestPackages(900, data)).toBeNull();
  });
});

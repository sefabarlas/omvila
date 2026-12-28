import { formatCount, formatMoney } from '@omvila/ui-web/format';
import pricingJson from '@content/pricing.json';
import { site } from './site';

// Fiyat ve plan bilgisi content/pricing.json'dan (tek kaynak, S-14). null değer "karar bekleniyor" demektir:
// köşeli parantezli yer tutucu sitede görünmez, yerine uydurmasız bir metin çıkar. Tutarlar KDV hariç kuruştur.

export interface PlanFeature {
  text: string;
}

export interface Plan {
  code: string;
  name: string;
  audience: string;
  monthlyPriceMinor: number | null;
  recommended: boolean;
  /** null: sınırsız */
  staffLimit: number | null;
  branchesIncluded: number;
  extraBranchMonthlyMinor: number | null;
  features: PlanFeature[];
}

export interface CreditPackage {
  code: string;
  credits: number;
  priceMinor: number | null;
}

export interface SmsEstimator {
  appointmentsDefault: number;
  appointmentsMin: number;
  appointmentsMax: number;
  appointmentsStep: number;
  appUserSharesPercent: number[];
  depositSharePercent: number;
  depositMessages: number;
}

export interface Pricing {
  trialDays: number;
  trialCredits: number;
  pastDueGraceDays: number;
  cardPaymentEnabled: boolean;
  vatNote: string | null;
  vatRatePercent: number;
  annualMonthsCharged: number;
  smsCharactersPerCredit: number;
  currency: string;
  plans: Plan[];
  creditPackages: CreditPackage[];
  smsEstimator: SmsEstimator;
}

export const pricing: Pricing = pricingJson;

export const pricePendingText = 'Fiyat yakında açıklanacak';

export type BillingPeriod = 'monthly' | 'yearly';

export function priceText(amountMinor: number | null, data: Pricing = pricing): string | null {
  return amountMinor === null ? null : formatMoney({ amountMinor, currency: data.currency });
}

/** KDV dahil tutar (kuruş, yuvarlanmış). */
export function withVat(amountMinor: number, data: Pricing = pricing): number {
  return Math.round((amountMinor * (100 + data.vatRatePercent)) / 100);
}

/** Dönemin KDV hariç tutarı; yıllıkta annualMonthsCharged ay bedeli. */
export function periodPriceMinor(
  plan: Plan,
  period: BillingPeriod,
  data: Pricing = pricing,
): number | null {
  if (plan.monthlyPriceMinor === null) return null;
  return period === 'yearly'
    ? plan.monthlyPriceMinor * data.annualMonthsCharged
    : plan.monthlyPriceMinor;
}

/** Yıllık ödemede hediye edilen ay sayısı ("2 ay hediye"). */
export function annualGiftMonths(data: Pricing = pricing): number {
  return 12 - data.annualMonthsCharged;
}

const unitDative = ['', '’e', '’ye', '’e', '’e', '’e', '’ya', '’ye', '’e', '’a'];
const tensDative = ['', '’a', '’ye', '’a', '’a', '’ye', '’a', '’e', '’e', '’a'];

/** Sayıya yönelme eki: 10 → "10’a", 5 → "5’e", 20 → "20’ye"; yüzler ve binler "’e". */
export function withDative(n: number): string {
  const unit = n % 10;
  const tens = Math.floor(n / 10) % 10;
  const suffix = unit !== 0 ? unitDative[unit] : tens !== 0 ? tensDative[tens] : '’e';
  return `${formatCount(n)}${suffix ?? ''}`;
}

/** Karşılaştırma tablosundaki personel hücresi: "1", "10’a kadar", "Sınırsız". */
export function staffCell(plan: Plan): string {
  if (plan.staffLimit === null) return 'Sınırsız';
  if (plan.staffLimit === 1) return '1';
  return `${withDative(plan.staffLimit)} kadar`;
}

export function staffText(plan: Plan): string {
  if (plan.staffLimit === null) return 'Sınırsız personel';
  if (plan.staffLimit === 1) return '1 personel';
  return `${formatCount(plan.staffLimit)} personele kadar`;
}

export function branchText(plan: Plan, data: Pricing = pricing): string {
  const base =
    plan.extraBranchMonthlyMinor === null
      ? `${formatCount(plan.branchesIncluded)} şube`
      : `${formatCount(plan.branchesIncluded)} şube dahil`;
  const extra = priceText(plan.extraBranchMonthlyMinor, data);
  return extra === null ? base : `${base}, ek şube ${extra}/ay`;
}

/** Plan kartındaki maddeler: personel, şube, sonra plana özgü maddeler. */
export function planBullets(plan: Plan, data: Pricing = pricing): string[] {
  return [staffText(plan), branchText(plan, data), ...plan.features.map((f) => f.text)];
}

export function creditsLabel(credits: number): string {
  return `${formatCount(credits)} SMS`;
}

/** "14 gün ücretsiz" */
export function trialText(data: Pick<Pricing, 'trialDays'> = pricing): string {
  return `${String(data.trialDays)} gün ücretsiz`;
}

/** SSS "Deneme bitince ne olur?" cevabı; kartla ödeme açık değilse (T-06) yalnız havale anılır. */
export function trialEndAnswer(data: Pricing = pricing): string {
  const method = data.cardPaymentEnabled ? 'kartla ya da havaleyle' : 'havaleyle';
  return (
    `Plan seçip ${method} ödersiniz. Ödeme yapılmazsa ${String(data.pastDueGraceDays)} gün hatırlatma yapılır, ` +
    `sonra panel ${String(site.readOnlyToCancelledDays)} gün salt okunur olur. Bu sürede öderseniz her şey kaldığı yerden açılır; ` +
    'ödemezseniz abonelik iptal edilir. Müşteri listenizi bu sürede de dışa aktarabilirsiniz.'
  );
}

/** Randevu başına SMS: onay + her hatırlatma. */
export function messagesPerAppointment(reminders: number[] = site.reminderOffsetsMinutes): number {
  return 1 + reminders.length;
}

export interface PackageChoice {
  /** Paket kodu → adet */
  counts: { pack: CreditPackage; count: number }[];
  credits: number;
  priceMinor: number;
}

/** İhtiyacı karşılayan en ucuz paket bileşimi; eşitlikte daha çok kontörlü olan. */
export function cheapestPackages(needed: number, data: Pricing = pricing): PackageChoice | null {
  const packs = data.creditPackages.filter(
    (p): p is CreditPackage & { priceMinor: number } => p.priceMinor !== null,
  );
  if (packs.length === 0) return null;
  const smallest = Math.min(...packs.map((p) => p.credits));
  let best: PackageChoice | null = null;
  const walk = (index: number, chosen: number[], credits: number, price: number) => {
    if (index === packs.length) {
      if (credits === 0 || credits < needed) return;
      if (
        !best ||
        price < best.priceMinor ||
        (price === best.priceMinor && credits > best.credits)
      ) {
        best = {
          counts: packs
            .map((pack, i) => ({ pack, count: chosen[i] ?? 0 }))
            .filter((c) => c.count > 0)
            .sort((a, b) => b.pack.credits - a.pack.credits),
          credits,
          priceMinor: price,
        };
      }
      return;
    }
    const pack = packs[index];
    if (!pack) return;
    const max = Math.ceil((needed + smallest) / pack.credits);
    for (let n = 0; n <= max; n += 1) {
      walk(index + 1, [...chosen, n], credits + n * pack.credits, price + n * pack.priceMinor);
    }
  };
  walk(0, [], 0, 0);
  return best;
}

export interface SmsEstimate {
  sms: number;
  choice: PackageChoice | null;
}

export function estimateSms(
  appointments: number,
  appUserSharePercent: number,
  depositEnabled: boolean,
  data: Pricing = pricing,
  reminders: number[] = site.reminderOffsetsMinutes,
): SmsEstimate {
  const e = data.smsEstimator;
  const regular =
    appointments * messagesPerAppointment(reminders) * (1 - appUserSharePercent / 100);
  const deposit = depositEnabled
    ? (appointments * e.depositSharePercent * e.depositMessages) / 100
    : 0;
  const sms = Math.round(regular + deposit);
  return { sms, choice: cheapestPackages(sms, data) };
}

/** "1.000’lik paket yeterli" ya da "1 × 5.000 + 2 × 1.000 paket" */
export function packageText(choice: PackageChoice): string {
  const [only] = choice.counts;
  if (choice.counts.length === 1 && only?.count === 1) {
    return `${formatCount(only.pack.credits)}’lik paket yeterli`;
  }
  return `${choice.counts.map((c) => `${String(c.count)} × ${formatCount(c.pack.credits)}`).join(' + ')} paket`;
}

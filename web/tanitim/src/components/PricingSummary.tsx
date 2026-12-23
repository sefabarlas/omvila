import { ArrowRight } from 'lucide-react';
import Link from 'next/link';
import { cx } from '@/lib/cx';
import { annualGiftMonths, branchText, priceText, pricing, staffText } from '@/lib/pricing';
import styles from './sections.module.css';
import ui from './ui.module.css';

function lowestMonthlyPrice(): string | null {
  const prices = pricing.plans
    .map((plan) => plan.monthlyPriceMinor)
    .filter((price): price is number => price !== null);
  return prices.length === 0 ? null : priceText(Math.min(...prices));
}

/** Fiyat özeti (ana sayfa, işletme türü sayfaları); tutarlar pricing.json'dan. */
export function PricingSummary() {
  const lowest = lowestMonthlyPrice();
  return (
    <section className={cx(ui.container, styles.section)}>
      <div className={styles.pricing} data-reveal>
        <div>
          <p className={ui.eyebrow}>Fiyatlar</p>
          <h2 className={styles.pricingTitle}>
            {lowest === null ? 'Planlar ve fiyatlar' : `Aylık ${lowest}’den başlayan planlar`}
          </h2>
          <p className={styles.pricingNote}>
            {pricing.vatNote ? `${pricing.vatNote} · ` : ''}Yıllık ödemede {annualGiftMonths()} ay
            hediye
          </p>
          <Link href="/fiyatlar/" className={cx(ui.button, ui.large, ui.secondary)}>
            Fiyatları gör
            <ArrowRight size={18} aria-hidden />
          </Link>
        </div>
        <ul className={styles.planTiles}>
          {pricing.plans.map((plan) => {
            const price = priceText(plan.monthlyPriceMinor);
            return (
              <li key={plan.code}>
                <strong className={styles.planName}>{plan.name}</strong>
                <span className={styles.planLimits}>
                  {staffText(plan)} · {branchText(plan)}
                </span>
                <span className={styles.planPrice}>
                  {price ?? 'Fiyat yakında açıklanacak'}
                  {price !== null && <small>/ay</small>}
                </span>
              </li>
            );
          })}
        </ul>
      </div>
    </section>
  );
}

'use client';

import { Check } from 'lucide-react';
import { useEffect, useRef, useState } from 'react';
import ui from '@/components/ui.module.css';
import { cx } from '@/lib/cx';
import { play, reducedMotion, tokenMs } from '@/lib/motion';
import {
  annualGiftMonths,
  periodPriceMinor,
  planBullets,
  pricePendingText,
  priceText,
  pricing,
  withVat,
} from '@/lib/pricing';
import type { BillingPeriod } from '@/lib/pricing';
import styles from './page.module.css';

// Fiyatlar.png: Aylık / Yıllık seçici ve üç plan kartı. Büyük rakam KDV hariç, altında KDV dahil tutar
// (KARAR-GUNLUGU, tanıtım sitesi yenilemesi). Yıllık = annualMonthsCharged ay bedeli.
export function BillingPlans({ signUpHref }: { signUpHref: string }) {
  const [period, setPeriod] = useState<BillingPeriod>('monthly');
  const changed = useRef(false);
  const list = useRef<HTMLUListElement>(null);

  // Dönem değişince tutarlar kısa bir yükselişle yenilenir (hareket notu); hareket azaltılmışsa yalnız opaklık.
  useEffect(() => {
    if (!changed.current) {
      changed.current = true;
      return;
    }
    const reduce = reducedMotion();
    for (const price of list.current?.querySelectorAll('[data-price]') ?? []) {
      play(
        price,
        reduce
          ? [{ opacity: 0 }, { opacity: 1 }]
          : [
              { opacity: 0, transform: 'translateY(6px)' },
              { opacity: 1, transform: 'none' },
            ],
        { duration: tokenMs('--sure-orta', 240), easing: 'ease-out' },
      );
    }
  }, [period]);

  const unit = period === 'yearly' ? '/yıl' : '/ay';
  return (
    <>
      <div className={styles.toggle} role="group" aria-label="Ödeme dönemi">
        <button
          type="button"
          aria-pressed={period === 'monthly'}
          onClick={() => {
            setPeriod('monthly');
          }}
        >
          Aylık
        </button>
        <button
          type="button"
          aria-pressed={period === 'yearly'}
          onClick={() => {
            setPeriod('yearly');
          }}
        >
          Yıllık <span className={styles.gift}>{annualGiftMonths()} ay hediye</span>
        </button>
      </div>

      <section aria-label="Planlar" className={styles.plansWrap}>
        <ul className={styles.plans} ref={list}>
          {pricing.plans.map((plan) => {
            const amount = periodPriceMinor(plan, period);
            const price = priceText(amount);
            return (
              <li
                key={plan.code}
                className={cx(styles.plan, plan.recommended && styles.recommended)}
                data-reveal
              >
                <div className={styles.planHead}>
                  <h2 className={styles.planName}>{plan.name}</h2>
                  {plan.recommended && <span className={styles.badge}>Önerilen</span>}
                </div>
                <p className={styles.audience}>{plan.audience}</p>
                {price === null || amount === null ? (
                  <p className={styles.pricePending}>{pricePendingText}</p>
                ) : (
                  <div data-price>
                    <p className={styles.price}>
                      <span className={styles.priceValue}>{price}</span>
                      <span className={styles.priceUnit}>{unit}</span>
                    </p>
                    {pricing.vatNote && <p className={styles.vatNote}>{pricing.vatNote}</p>}
                    <p className={styles.vatIncluded}>KDV dahil {priceText(withVat(amount))}</p>
                  </div>
                )}
                <ul className={styles.bullets}>
                  {planBullets(plan).map((text) => (
                    <li key={text}>
                      <Check size={18} aria-hidden />
                      {text}
                    </li>
                  ))}
                </ul>
                <a
                  href={signUpHref}
                  className={cx(ui.button, ui.large, plan.recommended ? ui.primary : ui.secondary)}
                >
                  Ücretsiz dene
                </a>
              </li>
            );
          })}
        </ul>
      </section>
    </>
  );
}

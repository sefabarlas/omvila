import Link from 'next/link';
import { cx } from '@/lib/cx';
import { pricing, trialText } from '@/lib/pricing';
import { signUpUrl } from '@/lib/site';
import styles from './sections.module.css';
import ui from './ui.module.css';

/** Sayfa sonundaki deneme çağrısı (ana sayfa, Kapora). */
export function TrialCta() {
  return (
    <section className={cx(ui.container, styles.section)}>
      <div className={styles.cta} data-reveal>
        <div>
          <h2 className={styles.ctaTitle}>{trialText()} deneyin</h2>
          <p className={styles.ctaText}>
            Kart gerekmez. Denemede {pricing.trialCredits} SMS kontörü hediye. Deneme bitince
            planınızı seçersiniz; seçmezseniz verileriniz silinmez.
          </p>
        </div>
        <div className={styles.ctaActions}>
          <a href={signUpUrl()} className={cx(ui.button, ui.large, ui.inverse)}>
            Ücretsiz dene
          </a>
          <Link href="/fiyatlar/" className={cx(ui.button, ui.large, ui.inverseGhost)}>
            Fiyatları gör
          </Link>
        </div>
      </div>
    </section>
  );
}

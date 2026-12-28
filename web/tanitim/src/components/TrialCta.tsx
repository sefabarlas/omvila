import Link from 'next/link';
import { cx } from '@/lib/cx';
import { signUpUrl } from '@/lib/site';
import { TrialGift, TrialText } from './TrialOffer';
import styles from './sections.module.css';
import ui from './ui.module.css';

/** Sayfa sonundaki deneme çağrısı (ana sayfa, Kapora). */
export function TrialCta() {
  return (
    <section className={cx(ui.container, styles.section)}>
      <div className={styles.cta} data-reveal>
        <div>
          <h2 className={styles.ctaTitle}>
            <TrialText /> deneyin
          </h2>
          <p className={styles.ctaText}>
            Kart gerekmez. <TrialGift /> Deneme bitince planınızı seçersiniz. Verilerinizi dışa
            aktarabilirsiniz.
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

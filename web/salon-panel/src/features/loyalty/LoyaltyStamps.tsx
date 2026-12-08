import { Check, Gift } from 'lucide-react';
import styles from './LoyaltyStamps.module.css';

export interface LoyaltyStampsProps {
  stampCount: number;
  stampTarget: number;
}

/**
 * Damga sırası (AyarlarSadakat önizlemesi, MusteriKarti): dolu damgalar onay işaretli, boşlar kesik çizgili, sonuncu hediye ikonu.
 * Görsel; anlamı yanındaki "7/10" metni taşır.
 */
export function LoyaltyStamps({ stampCount, stampTarget }: LoyaltyStampsProps) {
  const filled = Math.min(stampCount, stampTarget);
  return (
    <ol className={styles.stamps} aria-hidden="true">
      {Array.from({ length: stampTarget }, (_, index) => {
        const last = index === stampTarget - 1;
        if (index < filled) {
          return (
            <li key={index} className={styles.filled}>
              <Check size={12} strokeWidth={3} />
            </li>
          );
        }

        return (
          <li key={index} className={last ? styles.reward : styles.empty}>
            {last ? <Gift size={12} /> : null}
          </li>
        );
      })}
    </ol>
  );
}

import type { components } from '@omvila/api-client-ts';
import { formatDate } from '@omvila/ui-web/format';
import { branchToday, type Clock as ClockSource } from '@omvila/ui-web/time';
import { Check, Gift } from 'lucide-react';
import styles from './appointment.module.css';

type LoyaltyCardProgress = components['schemas']['LoyaltyCardProgress'];
type LoyaltyRewardSummary = components['schemas']['LoyaltyRewardSummary'];

interface LoyaltyCardProps {
  card: LoyaltyCardProgress;
  /** Randevu henüz tamamlanmadıysa "Damga, randevunuz tamamlanınca eklenir." eklenir. */
  active: boolean;
  timeZone: string;
  clock: ClockSource;
}

/** "31 Aralık"; şubede bugünden farklı yıldaysa "15 Mart 2027" (müşteri uygulaması Paketler.png deseni). */
export function expiryLabel(expiresOn: string, clock: ClockSource, timeZone: string): string {
  const year = expiresOn.slice(0, 4);
  const dayMonth = formatDate(expiresOn, 'dayMonth');
  return year === branchToday(clock, timeZone).slice(0, 4) ? dayMonth : `${dayMonth} ${year}`;
}

interface RewardGroup {
  serviceName: string;
  count: number;
  /** Gruptaki en erken son kullanım günü; hepsi süresizse null. */
  expiresOn: string | null;
}

/** Aynı hizmetin hakları tek satırda: "2 hediye hakkınız var · Fön". */
function groupRewards(rewards: LoyaltyRewardSummary[]): RewardGroup[] {
  const groups = new Map<string, RewardGroup>();
  for (const reward of rewards) {
    const group = groups.get(reward.serviceName);
    if (!group) {
      groups.set(reward.serviceName, {
        serviceName: reward.serviceName,
        count: 1,
        expiresOn: reward.expiresOn,
      });
      continue;
    }
    group.count += 1;
    if (reward.expiresOn && (!group.expiresOn || reward.expiresOn < group.expiresOn)) {
      group.expiresOn = reward.expiresOn;
    }
  }
  return [...groups.values()];
}

/**
 * Randevum "Sadakat kartınız 7/10" (Randevum.png, C6 kriter 12): damga dizisi (dolu damgalar, boş yuvalar, son yuva
 * hediye) ve "3 randevu sonra Fön hediye". Kullanılabilir hak varsa Paketler.png'deki hak kutusu. Bildirim yok
 * (kriter 14).
 */
export function LoyaltyCard({ card, active, timeZone, clock }: LoyaltyCardProps) {
  const { stampCount, stampTarget, remainingToReward, rewardServiceName } = card;
  // Son yuva hediye; damga yuvaları hedefin bir eksiği.
  const slots = Array.from(
    { length: Math.max(stampTarget - 1, 0) },
    (_, index) => index < stampCount,
  );
  const rewards = groupRewards(card.rewards);

  return (
    <section className={styles.card} aria-labelledby="sadakat-baslik">
      <div className={styles.loyaltyHeader}>
        <h2 id="sadakat-baslik" className={styles.cardTitle}>
          Sadakat kartınız
        </h2>
        <span
          className={styles.loyaltyCount}
          aria-label={`${String(stampTarget)} damgadan ${String(stampCount)}`}
        >
          {stampCount}/{stampTarget}
        </span>
      </div>
      <ol className={styles.stamps} aria-hidden="true">
        {slots.map((filled, index) => (
          <li
            key={index}
            className={filled ? styles.stampFilled : styles.stampEmpty}
            data-testid="loyalty-stamp"
            data-filled={filled}
          >
            {filled ? <Check size={14} strokeWidth={3} /> : null}
          </li>
        ))}
        <li className={styles.stampGift}>
          <Gift size={14} />
        </li>
      </ol>
      <p className={styles.muted}>
        {remainingToReward} randevu sonra {rewardServiceName} hediye.
        {active ? ' Damga, randevunuz tamamlanınca eklenir.' : null}
      </p>
      {rewards.map((reward) => (
        <div key={reward.serviceName} className={styles.reward}>
          <Gift size={18} aria-hidden="true" className={styles.rewardIcon} />
          <div className={styles.rewardBody}>
            <span className={styles.rewardTitle}>
              {reward.count} hediye hakkınız var · {reward.serviceName}
            </span>
            <span className={styles.rewardNote}>
              Randevunuzda işletmede kullanılır
              {reward.expiresOn
                ? ` · Son kullanım ${expiryLabel(reward.expiresOn, clock, timeZone)}`
                : null}
            </span>
          </div>
        </div>
      ))}
    </section>
  );
}

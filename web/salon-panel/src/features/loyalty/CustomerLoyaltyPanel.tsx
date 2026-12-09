import { Button } from '@omvila/ui-web/panel';
import { useQuery } from '@tanstack/react-query';
import { Gift } from 'lucide-react';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import { useSession } from '@/app/session';
import { AdjustLoyaltyModal } from './AdjustLoyaltyModal';
import { customerLoyaltyCardQuery } from './api';
import styles from './CustomerLoyalty.module.css';
import { LoyaltyStamps } from './LoyaltyStamps';

/**
 * Müşteri kartı sadakat bloğu (salon-paneli/MusteriKarti): "7/10 damga · 3 randevu sonra Fön hediye", damga sırası ve
 * kullanılabilir hak kutusu. Kural kapalıysa veya kart yüklenemezse blok hiç görünmez (kartın geri kalanını bekletmez).
 * "Düzelt" yalnız loyalty.adjust izninde (SadakatDuzelt).
 */
export function CustomerLoyaltyPanel({ brandCustomerId }: { brandCustomerId: string }) {
  const api = useApi();
  const { can } = useSession();
  const query = useQuery(customerLoyaltyCardQuery(api, brandCustomerId));
  const [adjusting, setAdjusting] = useState(false);
  const card = query.data;
  const program = card?.program;
  if (!card || !program) {
    return null;
  }

  const groups = groupRewards(card.rewards.map((reward) => reward.serviceName));
  return (
    <section className={styles.panel} aria-labelledby="musteri-sadakat">
      {adjusting ? (
        <AdjustLoyaltyModal
          brandCustomerId={brandCustomerId}
          card={card}
          stampTarget={program.stampTarget}
          onClose={() => {
            setAdjusting(false);
          }}
        />
      ) : null}
      <div className={styles.head}>
        <h2 id="musteri-sadakat" className={styles.title}>
          Sadakat kartı
        </h2>
        {can('loyalty.adjust') ? (
          <Button
            size="sm"
            variant="ghost"
            aria-label="Damgayı düzelt"
            onClick={() => {
              setAdjusting(true);
            }}
          >
            Düzelt
          </Button>
        ) : null}
      </div>
      <p className={styles.progress}>
        <span className={styles.count}>
          {`${String(card.stampCount)}/${String(program.stampTarget)}`}
        </span>
        <span className={styles.muted}>
          {`damga · ${String(card.remainingToReward ?? program.stampTarget)} randevu sonra ${program.rewardServiceName} hediye`}
        </span>
      </p>
      <LoyaltyStamps stampCount={card.stampCount} stampTarget={program.stampTarget} />
      {groups.map(({ name, count }) => (
        <div key={name} className={styles.reward}>
          <Gift size={18} aria-hidden="true" className={styles.rewardIcon} />
          <div className={styles.rewardText}>
            <strong>{`${String(count)} hediye hakkı · ${name}`}</strong>
            <span>Tamamla ve ödeme al ekranında kullanılır</span>
          </div>
        </div>
      ))}
    </section>
  );
}

/** Aynı hizmetin hakları tek kutuda sayılır ("2 hediye hakkı · Fön"); sıra ilk kazanılana göre. */
function groupRewards(names: string[]): { name: string; count: number }[] {
  const counts = new Map<string, number>();
  for (const name of names) {
    counts.set(name, (counts.get(name) ?? 0) + 1);
  }

  return [...counts].map(([name, count]) => ({ name, count }));
}

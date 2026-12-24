import { Badge } from '@omvila/ui-web/panel';
import cardStyles from '@/shared/Card.module.css';
import styles from './Brands.module.css';
import { shortDateTime } from './labels';
import type { BrandDetail } from './labels';

type Onboarding = NonNullable<BrandDetail['onboarding']>;
type Timeline = NonNullable<BrandDetail['timeline']>;
type StepKey = Onboarding['checklist']['steps'][number]['key'];

const stepLabels: Record<StepKey, string> = {
  BusinessCreated: 'İşletme',
  WorkingHours: 'Çalışma saatleri',
  Services: 'Hizmetler',
  Staff: 'Personel',
  ShareBookingLink: 'Bağlantıyı paylaşma',
};

/** PMarkaDetayKurulum "Kurulum": salonun kurulum listesiyle aynı beş adım. Kurulumu biten markada gösterilmez. */
export function OnboardingCard({ onboarding }: { onboarding: Onboarding }) {
  const { steps, completedCount, totalCount } = onboarding.checklist;
  const missing = (key: StepKey) => steps.some((step) => step.key === key && !step.done);
  const blockers = [
    missing('WorkingHours') ? 'çalışma saatleri' : null,
    missing('Services') ? 'hizmet' : null,
  ].filter((name) => name !== null);
  return (
    <section className={cardStyles.card} aria-labelledby="marka-kurulum">
      <div className={cardStyles.cardHead}>
        <h2 id="marka-kurulum" className={cardStyles.cardTitle}>
          Kurulum
        </h2>
        <span
          className={cardStyles.muted}
        >{`${String(completedCount)}/${String(totalCount)} tamam`}</span>
      </div>
      <div>
        <progress
          className={styles.progress}
          value={completedCount}
          max={totalCount}
          aria-label="Tamamlanan kurulum adımı"
        />
        <ul className={styles.steps}>
          {steps.map((step) => (
            <li key={step.key} className={styles.step}>
              {stepLabels[step.key]}
              <Badge tone={step.done ? 'basari' : 'uyari'}>{step.done ? 'Tamam' : 'Eksik'}</Badge>
            </li>
          ))}
        </ul>
        {onboarding.canTakeBookings || blockers.length === 0 ? null : (
          <p className={styles.cardNote}>
            {`${capitalize(blockers.join(' ve '))} girilene kadar rezervasyon sayfasından randevu alınamaz.`}
          </p>
        )}
      </div>
    </section>
  );
}

const capitalize = (text: string) => text.charAt(0).toLocaleUpperCase('tr') + text.slice(1);

/** PMarkaDetay "Zaman çizelgesi": gerçekleşmeyen adım "Henüz yok". */
export function TimelineCard({ timeline }: { timeline: Timeline }) {
  const rows: [string, string | null][] = [
    ['Kayıt', timeline.signedUpUtc],
    ['İlk hizmet', timeline.firstServiceUtc],
    ['İlk randevu', timeline.firstAppointmentUtc],
    ['İlk online randevu', timeline.firstOnlineAppointmentUtc],
    ['İlk abonelik ödemesi', timeline.firstSubscriptionPaymentUtc],
  ];
  return (
    <section className={cardStyles.card} aria-labelledby="zaman-cizelgesi">
      <h2 id="zaman-cizelgesi" className={cardStyles.cardTitle}>
        Zaman çizelgesi
      </h2>
      <dl className={`${styles.facts ?? ''} ${styles.timeline ?? ''}`}>
        {rows.map(([label, utc]) => (
          <div key={label} className={`${styles.fact ?? ''} ${utc ? (styles.reached ?? '') : ''}`}>
            <dt>{label}</dt>
            <dd>{utc ? shortDateTime(utc) : 'Henüz yok'}</dd>
          </div>
        ))}
      </dl>
    </section>
  );
}

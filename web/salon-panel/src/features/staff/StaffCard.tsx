import { Avatar, Badge } from '@omvila/ui-web/panel';
import type { CSSProperties } from 'react';
import type { StaffSummary } from './api';
import styles from './Staff.module.css';

/** Kart istatistikleri; değer yoksa (izin yok, yükleniyor, satır yok) "—" (bento kuralı, sahte sayı yok). */
export interface StaffCardMetrics {
  /** Bu hafta tamamlanan randevu (manageGetCommissionReport). */
  weekAppointments?: string | undefined;
  /** Bu haftanın doluluğu (manageGetOverview weeklyOccupancy). */
  occupancy?: string | undefined;
  /** Bu ayın primi (manageGetCommissionReport). */
  monthCommission?: string | undefined;
}

/** Personel kartı (salon-paneli/Personel; T-44 (1)). Takvim rengi avatar halkasında. */
export function StaffCard({
  person,
  selected,
  metrics = {},
  onSelect,
}: {
  person: StaffSummary;
  selected: boolean;
  metrics?: StaffCardMetrics;
  onSelect: () => void;
}) {
  const name = person.displayName ?? person.fullName;
  const ring = { '--halka': person.calendarColor } as CSSProperties;
  return (
    <button type="button" className={styles.card} aria-pressed={selected} onClick={onSelect}>
      <span className={styles.cardHead}>
        <span className={styles.ring} style={ring}>
          <Avatar name={name} src={person.photoUrl ?? null} />
        </span>
        <span className={styles.personText}>
          <span className={styles.name}>{name}</span>
          {person.title ? <span className={styles.title}>{person.title}</span> : null}
        </span>
      </span>
      <span className={styles.metrics}>
        {(
          [
            ['Bu hafta', metrics.weekAppointments],
            ['Doluluk', metrics.occupancy],
            ['Bu ay prim', metrics.monthCommission],
          ] as const
        ).map(([label, value]) => (
          <span key={label} className={styles.metric}>
            <span className={styles.metricLabel}>{label}</span>
            <span className={styles.metricValue}>{value ?? '—'}</span>
          </span>
        ))}
      </span>
      <span className={styles.badges}>
        {person.membershipStatus === 'Invited' ? (
          <Badge tone="bilgi">Davet gönderildi</Badge>
        ) : null}
        {person.isBookableOnline ? (
          <Badge tone="basari">Online randevuya açık</Badge>
        ) : (
          <Badge>Yalnızca panelden</Badge>
        )}
      </span>
    </button>
  );
}

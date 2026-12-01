import { BookingStatusBadge } from '@omvila/ui-web/booking';
import { formatDate, formatDuration, formatTime, initials } from '@omvila/ui-web/format';
import type { StatusKey } from '@omvila/ui-web/status';
import { toBranchDate } from '@omvila/ui-web/time';
import type { ReactNode } from 'react';
import type { PublicAppointment } from './booking-api';
import styles from './AppointmentCard.module.css';

interface AppointmentCardProps {
  appointment: PublicAppointment;
  status: StatusKey;
  /** Bölgenin erişilebilir adı ("Talep özeti", "Randevu bilgileri"). */
  label: string;
  /** Alt satır: tutar ve not. */
  children?: ReactNode;
}

/**
 * Sonuç ekranlarının açık kartı (Talep.png, Basari.png): logo, salon adı, hizmet ve personel, durum rozeti,
 * Tarih/Saat/Süre kutusu, alt satır.
 */
export function AppointmentCard({ appointment, status, label, children }: AppointmentCardProps) {
  const { brand, timeZone, startUtc } = appointment;
  const minutes = Math.round(
    (new Date(appointment.endUtc).getTime() - new Date(startUtc).getTime()) / 60_000,
  );
  const staff = [...new Set(appointment.items.map((item) => item.staffName).filter(Boolean))];
  const details = [appointment.items.map((item) => item.serviceName).join(', '), ...staff].join(
    ' · ',
  );

  return (
    <section className={styles.card} aria-label={label}>
      <div className={styles.head}>
        <span className={styles.logo} aria-hidden="true">
          {brand.logoUrl ? <img src={brand.logoUrl} alt="" /> : initials(brand.name)}
        </span>
        <span className={styles.headText}>
          <strong className={styles.salon}>{brand.name}</strong>
          <span className={styles.details}>{details}</span>
        </span>
        <BookingStatusBadge status={status} />
      </div>
      <dl className={styles.facts}>
        <div>
          <dt>Tarih</dt>
          <dd>{formatDate(toBranchDate(new Date(startUtc), timeZone), 'short')}</dd>
        </div>
        <div>
          <dt>Saat</dt>
          <dd>{formatTime(startUtc, timeZone)}</dd>
        </div>
        <div>
          <dt>Süre</dt>
          <dd>{formatDuration(minutes)}</dd>
        </div>
      </dl>
      {children ? <div className={styles.foot}>{children}</div> : null}
    </section>
  );
}

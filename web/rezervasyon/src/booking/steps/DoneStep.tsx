import { formatMoney } from '@omvila/ui-web/format';
import { displayStatus } from '@omvila/ui-web/status';
import { Check, MapPin, Phone } from 'lucide-react';
import { LinkButton } from '@/components/LinkButton';
import { directionsUrl } from '@/lib/directions';
import { sentTo } from '@/lib/sent-to';
import { AppointmentCard } from '../AppointmentCard';
import cardStyles from '../AppointmentCard.module.css';
import type { PublicAppointment } from '../booking-api';
import styles from './steps.module.css';

interface DoneStepProps {
  appointment: PublicAppointment;
  phoneMasked: string;
  /** Marka fiyat göstermiyorsa tutar satırı yazılmaz. */
  showPrices: boolean;
}

/** Erişim kodundan bu sitedeki randevu sayfası (manageUrl'nin kökü ortama göre değişir; yol aynıdır). */
const managePath = (accessCode: string) => `/r/${encodeURIComponent(accessCode)}`;

/**
 * Başarı (Basari.png). "Randevunuz onaylandı" yalnız gerçekten onaylı randevuda (S-03); onay bekleyen talep
 * RequestStep'te (Talep.png), kapora bekleyen randevu DepositStep'te (Havale.png). Kart Talep ile aynı açık kart. Takvime ekleme (dosya indirme) ve
 * uygulama tanıtımı bu dilimde yok.
 */
export function DoneStep({ appointment, phoneMasked, showPrices }: DoneStepProps) {
  const confirmed = appointment.status === 'Confirmed';
  const { branch } = appointment;
  const directions = directionsUrl(branch);

  return (
    <div className={styles.stack}>
      <span className={styles.doneIcon} aria-hidden="true">
        <Check size={36} strokeWidth={2.5} />
      </span>
      <div className={styles.center} role="status">
        <h2 className={styles.titleMedium}>
          {confirmed ? 'Randevunuz onaylandı' : 'Talebiniz alındı'}
        </h2>
        <p className={styles.note}>
          {confirmed
            ? `Onay mesajını ${sentTo(phoneMasked)} gönderdik.`
            : `İşletme onaylayınca ${sentTo(phoneMasked)} haber veririz.`}
        </p>
      </div>
      <AppointmentCard
        appointment={appointment}
        status={displayStatus(appointment.displayStatus) ?? 'onay'}
        label="Randevu bilgileri"
      >
        {showPrices ? (
          <strong className={cardStyles.total}>{formatMoney(appointment.total)} yerinde</strong>
        ) : null}
      </AppointmentCard>
      <div className={styles.actions}>
        {directions ? (
          <LinkButton href={directions} icon={<MapPin size={18} />}>
            Yol tarifi
          </LinkButton>
        ) : null}
        {branch.phone ? (
          <LinkButton href={`tel:${branch.phone}`} icon={<Phone size={18} />}>
            İşletmeyi ara
          </LinkButton>
        ) : null}
      </div>
      <p className={[styles.note, styles.center].join(' ')}>
        Randevunuzu mesajdaki bağlantıdan veya{' '}
        <a className={styles.linkButton} href={managePath(appointment.accessCode)}>
          randevu sayfanızdan
        </a>{' '}
        değiştirebilir ya da iptal edebilirsiniz.
      </p>
    </div>
  );
}

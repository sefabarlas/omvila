import { resolveChannels, viaChannels } from '@omvila/ui-web/channels';
import { formatMoney } from '@omvila/ui-web/format';
import type { Clock } from '@omvila/ui-web/time';
import { Clock as ClockIcon, Info } from 'lucide-react';
import { responseSentence, responseWindow } from '@/lib/approval';
import { sentTo } from '@/lib/sent-to';
import { AppointmentCard } from '../AppointmentCard';
import cardStyles from '../AppointmentCard.module.css';
import type { PublicAppointment } from '../booking-api';
import styles from './RequestStep.module.css';
import shared from './steps.module.css';

interface RequestStepProps {
  appointment: PublicAppointment;
  phoneMasked: string;
  /** Marka fiyat göstermiyorsa tutar satırı yazılmaz. */
  showPrices: boolean;
  clock: Clock;
}

/**
 * Talep (Talep.png): onay gerektiren salonda oluşturulan randevu (A1). Durum "Onay bekliyor"; "onaylandı" yazılmaz
 * (S-03). Kalan yanıt süresi `holdExpiresUtc`'den; salon yanıtlamazsa talep iptal olur ve müşteriye SMS gider.
 */
export function RequestStep({ appointment, phoneMasked, showPrices, clock }: RequestStepProps) {
  const { brand } = appointment;
  const window = responseWindow(appointment.holdExpiresUtc, clock);

  return (
    <div className={shared.stack}>
      <span className={styles.icon} aria-hidden="true">
        <ClockIcon size={32} strokeWidth={2} />
      </span>
      <div className={shared.center} role="status">
        <h2 className={shared.titleMedium}>Talebiniz alındı</h2>
        <p className={styles.lead}>
          {responseSentence(brand.name, window)} Onaylandığında {sentTo(phoneMasked)}{' '}
          {viaChannels(resolveChannels(appointment.messageChannels))} haber vereceğiz.
        </p>
      </div>

      <AppointmentCard appointment={appointment} status="onay" label="Talep özeti">
        {showPrices ? (
          <strong className={cardStyles.total}>{formatMoney(appointment.total)}</strong>
        ) : null}
        <span className={cardStyles.footNote}>İşletme onaylayınca haber vereceğiz</span>
      </AppointmentCard>

      <div className={shared.infoBox}>
        <Info size={20} aria-hidden="true" className={styles.infoIcon} />
        <p>
          Saat sizin için ayrıldı. İşletme yanıt vermezse talep düşer ve size haber veririz; başka
          bir saat seçebilirsiniz.
        </p>
      </div>

      <a className={styles.back} href={`/${encodeURIComponent(brand.slug)}`}>
        İşletme sayfasına dön
      </a>
    </div>
  );
}

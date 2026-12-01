import { Button } from '@omvila/ui-web/panel';
import { Plus } from 'lucide-react';
import { useId } from 'react';
import type { ReactNode } from 'react';
import styles from './NewAppointment.module.css';

const readOnlyReason = 'Abonelik salt okunur; yeni randevu eklenemez.';

/**
 * Üst bardaki "Randevu ekle" (sayfanın tek primary eylemi). Salt okunur abonelikte pasiftir ve nedeni yanında yazar
 * (kabul kriteri 17; durum-makinesi.md § Abonelik, S-05). Başka bir neden (takvimde kapalı gün) `disabledReason`
 * ile verilir; buton yine pasif olur ve neden yanında yazar.
 */
export function NewAppointmentButton({
  readOnly,
  disabledReason,
  onClick,
  label = 'Randevu ekle',
  icon = <Plus size={16} aria-hidden="true" />,
}: {
  readOnly: boolean;
  /** Pasiflik nedeni ("Salon bu gün kapalı; randevu eklenemez."); salt okunur abonelik önce gelir. */
  disabledReason?: string | undefined;
  onClick: () => void;
  /** Müşteri kartında "Randevu ver". */
  label?: string;
  icon?: ReactNode;
}) {
  const reasonId = useId();
  const reason = readOnly ? readOnlyReason : disabledReason;
  return (
    <span className={styles.topbarAction}>
      {reason ? (
        <span id={reasonId} className={readOnly ? styles.reason : styles.reasonMuted}>
          {reason}
        </span>
      ) : null}
      <Button
        variant="primary"
        icon={icon}
        disabled={reason !== undefined}
        aria-describedby={reason ? reasonId : undefined}
        onClick={onClick}
      >
        {label}
      </Button>
    </span>
  );
}

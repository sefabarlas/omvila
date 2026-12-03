'use client';

import { useId, useState } from 'react';
import type { CSSProperties } from 'react';
import { formatCount } from '@omvila/ui-web/format';
import { estimateSms, packageText, priceText, pricing, withVat } from '@/lib/pricing';
import styles from './page.module.css';

// Fiyatlar.png "Gönderdiğiniz kadar ödeyin": aylık randevu, uygulamayı kullanan müşteri oranı ve kapora
// seçimine göre aylık SMS ve en ucuz kontör paketi. Varsayımlar pricing.json smsEstimator'da ve sayfada yazılı.
export function SmsEstimator() {
  const e = pricing.smsEstimator;
  const id = useId();
  const [appointments, setAppointments] = useState(e.appointmentsDefault);
  const [share, setShare] = useState(e.appUserSharesPercent[0] ?? 0);
  const [deposit, setDeposit] = useState(false);
  const { sms, choice } = estimateSms(appointments, share, deposit);
  const fill = ((appointments - e.appointmentsMin) / (e.appointmentsMax - e.appointmentsMin)) * 100;
  const ticks = [e.appointmentsMin, 500, 1000, 1500, e.appointmentsMax].filter(
    (t, i, all) => t >= e.appointmentsMin && t <= e.appointmentsMax && all.indexOf(t) === i,
  );

  return (
    <div className={styles.estimator}>
      <div className={styles.inputs}>
        <div>
          <div className={styles.inputHead}>
            <label htmlFor={`${id}-randevu`} className={styles.inputLabel}>
              Aylık randevu sayısı
            </label>
            <output htmlFor={`${id}-randevu`} className={styles.inputValue}>
              {formatCount(appointments)}
            </output>
          </div>
          <input
            id={`${id}-randevu`}
            className={styles.range}
            style={{ '--dolgu': `${String(fill)}%` } as CSSProperties}
            type="range"
            min={e.appointmentsMin}
            max={e.appointmentsMax}
            step={e.appointmentsStep}
            value={appointments}
            aria-valuetext={`Ayda ${formatCount(appointments)} randevu`}
            onChange={(event) => {
              setAppointments(Number(event.target.value));
            }}
          />
          <div className={styles.ticks} aria-hidden>
            {ticks.map((t) => (
              <span key={t}>{formatCount(t)}</span>
            ))}
          </div>
        </div>
        <div>
          <p className={styles.inputLabel} id={`${id}-oran`}>
            Uygulamayı kullanan müşteri oranı
          </p>
          <div className={styles.toggle} role="group" aria-labelledby={`${id}-oran`}>
            {e.appUserSharesPercent.map((value) => (
              <button
                key={value}
                type="button"
                aria-pressed={share === value}
                onClick={() => {
                  setShare(value);
                }}
              >
                %{value}
              </button>
            ))}
          </div>
        </div>
        <button
          type="button"
          className={styles.switch}
          aria-pressed={deposit}
          onClick={() => {
            setDeposit(!deposit);
          }}
        >
          <span className={styles.switchTrack} aria-hidden />
          Kapora isteniyor
        </button>
      </div>

      <div className={styles.result} aria-live="polite">
        <p className={styles.inputLabel}>Ayda yaklaşık</p>
        <p className={styles.resultBig}>{formatCount(sms)} SMS</p>
        {choice && (
          <>
            <p className={styles.resultLine}>{packageText(choice)}</p>
            <p className={styles.resultPrice}>{priceText(choice.priceMinor)} + KDV</p>
            <p className={styles.resultSmall}>
              KDV dahil {priceText(withVat(choice.priceMinor))} · randevu başına yaklaşık{' '}
              {priceText(Math.round(choice.priceMinor / appointments))}
            </p>
          </>
        )}
      </div>
    </div>
  );
}

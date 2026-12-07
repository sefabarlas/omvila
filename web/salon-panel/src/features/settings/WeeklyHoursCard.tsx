import { Button, IconButton, Switch, TextField } from '@omvila/ui-web/panel';
import { Plus, X } from 'lucide-react';
import type { Dispatch, ReactNode, SetStateAction } from 'react';
import {
  dayNames,
  endsNextDay,
  maxIntervalsPerDay,
  removeInterval,
  setDayOpen,
  weekDayError,
} from './hours';
import type { DayDraft, IntervalDraft } from './hours';
import styles from './Settings.module.css';
import { SettingsCard } from './SettingsLayout';

export interface WeeklyHoursCardProps {
  branchName: string;
  days: readonly DayDraft[];
  /** Güncellemeler en son duruma uygulanır (dokunmatikte saat alanı odaktan çıkarken anahtara basılabilir). */
  onChange: Dispatch<SetStateAction<DayDraft[]>>;
  /** Kaydet denendi mi: hatalar ancak o zaman gösterilir. */
  showErrors: boolean;
  /** Kartın altında eylem (personel ekranında "Saatleri kaydet"). */
  footer?: ReactNode;
  /** Başlığın sağında gösterge (personel ekranında "Takvim rengi"). */
  aside?: ReactNode;
  /** Personel ölçüsü (salon-paneli/Personel): başlık kart başlığı ölçüsünde, gün adı sütunu dar. */
  compactTitle?: boolean;
  /** Ertesi gün en geç bitiş (sözleşme WeeklyHours.latestNextDayEnd; T-163). */
  latestNextDayEnd?: string | undefined;
}

/**
 * "Kadıköy · çalışma saatleri": her gün açık/kapalı ve en fazla dört aralık (mola iki aralık arasıdır). Her aralıkta ×
 * vardır; tek aralığı kaldırmak günü kapatır (removeInterval). Bitiş başlangıçtan önceyse aralık ertesi güne taşar ve
 * bitişin yanında "ertesi gün" yazar (T-163).
 */
export function WeeklyHoursCard({
  branchName,
  days,
  onChange,
  showErrors,
  footer,
  aside,
  compactTitle,
  latestNextDayEnd,
}: WeeklyHoursCardProps) {
  const update = (dayOfWeek: number, change: (day: DayDraft) => DayDraft) => {
    onChange((current) => current.map((day) => (day.dayOfWeek === dayOfWeek ? change(day) : day)));
  };

  const setInterval = (day: DayDraft, index: number, patch: Partial<IntervalDraft>) => {
    update(day.dayOfWeek, (d) => ({
      ...d,
      intervals: d.intervals.map((i, n) => (n === index ? { ...i, ...patch } : i)),
    }));
  };

  return (
    <SettingsCard
      title={`${branchName} · çalışma saatleri`}
      aside={aside}
      compactTitle={compactTitle}
      description="Gün içinde birden fazla aralık tanımlayabilirsiniz (ör. 10:00–13:00 ve 14:00–20:00). Bitiş başlangıçtan önceyse aralık ertesi güne taşar (ör. 18:00–02:00)."
    >
      <ul
        className={compactTitle ? `${styles.rows ?? ''} ${styles.narrowRows ?? ''}` : styles.rows}
      >
        {days.map((day, dayIndex) => {
          const name = dayNames[day.dayOfWeek - 1] ?? '';
          const error = showErrors ? weekDayError(days, dayIndex, latestNextDayEnd) : undefined;
          const errorId = `gun-${String(day.dayOfWeek)}-hata`;
          return (
            <li key={day.dayOfWeek} className={styles.dayRow}>
              <span className={styles.dayName}>{name}</span>
              <Switch
                label={`${name} açık`}
                hideLabel
                checked={day.open}
                onChange={(event) => {
                  const open = event.target.checked;
                  onChange((current) => setDayOpen(current, day.dayOfWeek, open));
                }}
              />
              {day.open ? (
                <div className={styles.dayIntervals}>
                  {day.intervals.map((interval, index) => {
                    const label = `${name} ${String(index + 1)}. aralık`;
                    const nextDay = endsNextDay(interval);
                    return (
                      <div key={index} className={styles.interval}>
                        <TextField
                          className={styles.timeField}
                          type="time"
                          label={`${label} başlangıç`}
                          hideLabel
                          value={interval.start}
                          aria-invalid={error ? true : undefined}
                          aria-describedby={error ? errorId : undefined}
                          onChange={(event) => {
                            setInterval(day, index, { start: event.target.value });
                          }}
                        />
                        <span aria-hidden="true">–</span>
                        <TextField
                          className={styles.timeField}
                          type="time"
                          label={nextDay ? `${label} bitiş (ertesi gün)` : `${label} bitiş`}
                          hideLabel
                          value={interval.end}
                          aria-invalid={error ? true : undefined}
                          aria-describedby={error ? errorId : undefined}
                          onChange={(event) => {
                            setInterval(day, index, { end: event.target.value });
                          }}
                        />
                        {nextDay ? <span className={styles.nextDay}>ertesi gün</span> : null}
                        <IconButton
                          size="sm"
                          label={`${label} kaldır`}
                          icon={<X size={16} />}
                          onClick={() => {
                            onChange((current) => removeInterval(current, day.dayOfWeek, index));
                          }}
                        />
                      </div>
                    );
                  })}
                  {day.intervals.length < maxIntervalsPerDay ? (
                    <Button
                      variant="ghost"
                      size="sm"
                      icon={<Plus size={16} aria-hidden="true" />}
                      aria-label={`Aralık ekle: ${name}`}
                      onClick={() => {
                        update(day.dayOfWeek, (d) => ({
                          ...d,
                          intervals: [...d.intervals, { start: '', end: '' }],
                        }));
                      }}
                    >
                      Aralık ekle
                    </Button>
                  ) : null}
                  {error ? (
                    <p id={errorId} className={styles.dayError}>
                      {error}
                    </p>
                  ) : null}
                </div>
              ) : (
                <span className={styles.dayClosed}>Kapalı</span>
              )}
            </li>
          );
        })}
      </ul>
      {footer ? <div className={styles.cardFoot}>{footer}</div> : null}
    </SettingsCard>
  );
}

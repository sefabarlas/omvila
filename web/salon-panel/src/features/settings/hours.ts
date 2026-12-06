import { daysBetween } from '@omvila/ui-web/time';
import type { components } from '@omvila/api-client-ts';

export type WeeklyHours = components['schemas']['WeeklyHours'];
export type WorkingHoursOverride = components['schemas']['WorkingHoursOverride'];

export interface IntervalDraft {
  start: string;
  end: string;
}

export interface DayDraft {
  /** ISO gün: 1 = Pazartesi … 7 = Pazar. */
  dayOfWeek: number;
  open: boolean;
  intervals: IntervalDraft[];
}

export const dayNames = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

/** Sözleşme: günde en fazla 4 aralık (WeeklyHours). */
export const maxIntervalsPerDay = 4;

/** Sunucudaki haftalık saatler → yedi günlük taslak (listede olmayan gün kapalı). */
export function toDrafts(hours: WeeklyHours): DayDraft[] {
  return dayNames.map((_, index) => {
    const dayOfWeek = index + 1;
    const day = hours.days.find((d) => d.dayOfWeek === dayOfWeek);
    return {
      dayOfWeek,
      open: day !== undefined,
      intervals: day ? day.intervals.map((i) => ({ start: i.start, end: i.end })) : [],
    };
  });
}

/** Taslak → gönderilecek haftalık saatler (kapalı gün listeye girmez). */
export function toWeeklyHours(drafts: readonly DayDraft[]): WeeklyHours {
  return {
    days: drafts
      .filter((d) => d.open)
      .map((d) => ({
        dayOfWeek: d.dayOfWeek,
        intervals: [...d.intervals].sort((a, b) => a.start.localeCompare(b.start)),
      })),
  };
}

/**
 * Gün açılınca önerilen aralıklar: en yakın önceki (yoksa sonraki) açık günün saatleri. Hiç açık gün yoksa boş bir
 * aralık (saatler kodda sabit yazılmaz; kullanıcı girer).
 */
export function suggestedIntervals(
  drafts: readonly DayDraft[],
  dayOfWeek: number,
): IntervalDraft[] {
  const open = drafts.filter((d) => d.open && hasHours(d));
  const before = [...open].reverse().find((d) => d.dayOfWeek < dayOfWeek);
  const source = before ?? open.find((d) => d.dayOfWeek > dayOfWeek);
  return source
    ? source.intervals.filter(isFilled).map((i) => ({ ...i }))
    : [{ start: '', end: '' }];
}

const isFilled = (interval: IntervalDraft) => interval.start !== '' && interval.end !== '';

/** Günün en az bir dolu (başlangıç ve bitişi girilmiş) aralığı var mı. */
const hasHours = (day: DayDraft) => day.intervals.some(isFilled);

/**
 * Günü açar veya kapatır. Açılan günün dolu saati yoksa (ör. önceden açılıp boş bırakılmış) önerilen saatler gelir;
 * dolu saatleri olan gün kendi saatlerini korur. Kapanan günün saatleri, yeniden açılırsa diye tutulur.
 */
export function setDayOpen(
  drafts: readonly DayDraft[],
  dayOfWeek: number,
  open: boolean,
): DayDraft[] {
  return drafts.map((d) => {
    if (d.dayOfWeek !== dayOfWeek) {
      return d;
    }

    if (!open) {
      return { ...d, open: false };
    }

    return {
      ...d,
      open: true,
      intervals: hasHours(d) ? d.intervals : suggestedIntervals(drafts, dayOfWeek),
    };
  });
}

/**
 * Günün bir aralığını kaldırır. Tek aralık kaldırılınca gün kapanır (salon-paneli/Personel ve AyarlarSube tek
 * aralıklı günde de × gösterir); saat tutulmaz, gün yeniden açılınca önerilen saatler gelir.
 */
export function removeInterval(
  drafts: readonly DayDraft[],
  dayOfWeek: number,
  index: number,
): DayDraft[] {
  return drafts.map((d) => {
    if (d.dayOfWeek !== dayOfWeek) {
      return d;
    }

    const intervals = d.intervals.filter((_, n) => n !== index);
    return intervals.length === 0 ? { ...d, open: false, intervals } : { ...d, intervals };
  });
}

const minutesPerDay = 24 * 60;

const toMinutes = (time: string) => {
  const [hour = '0', minute = '0'] = time.split(':');
  return Number(hour) * 60 + Number(minute);
};

/**
 * Aralık gece yarısını aşıyor mu (T-163): bitiş başlangıçtan önceyse veya 00:00 ise aralık ertesi gün biter
 * ("18:00–02:00"). Eşit saatler geçersizdir, ertesi güne taşmaz.
 */
export function endsNextDay(interval: IntervalDraft): boolean {
  return isFilled(interval) && interval.end < interval.start;
}

/** Aralığın günün başından itibaren dakikaları; ertesi güne taşan bitiş 24 saat eklenerek. */
const span = (interval: IntervalDraft) => {
  const start = toMinutes(interval.start);
  const end = toMinutes(interval.end);
  return { start, end: endsNextDay(interval) ? end + minutesPerDay : end };
};

export interface DayErrorOptions {
  /** Ertesi gün en geç bitiş (sözleşme WeeklyHours.latestNextDayEnd); yoksa yalnız sunucu denetler. */
  latestNextDayEnd?: string | undefined;
  /** Önceki gün (pazartesi için pazar): ertesi güne taşan aralığı bu günün aralıklarıyla örtüşmemeli. */
  previous?: DayDraft | undefined;
}

/**
 * Bir günün hatası (kabul kriteri 5, T-163): eksik saat, aynı başlangıç ve bitiş, ertesi gün sınırını aşan bitiş,
 * örtüşen aralıklar ve önceki günden taşan saatlerle örtüşme. Sunucu da aynı kuralları doğrular (validation_failed).
 */
export function dayError(day: DayDraft, options: DayErrorOptions = {}): string | undefined {
  if (!day.open) {
    return undefined;
  }

  if (day.intervals.length === 0 || day.intervals.some((i) => i.start === '' || i.end === '')) {
    return 'Başlangıç ve bitiş saatini girin.';
  }

  if (day.intervals.some((i) => i.end === i.start)) {
    return 'Bitiş saati başlangıçla aynı olamaz.';
  }

  const latest = options.latestNextDayEnd;
  if (latest !== undefined && day.intervals.some((i) => endsNextDay(i) && i.end > latest)) {
    return `Ertesi güne taşan aralığın bitişi en geç ${latest} olabilir.`;
  }

  const sorted = day.intervals.map(span).sort((a, b) => a.start - b.start);
  for (let index = 1; index < sorted.length; index++) {
    const previous = sorted[index - 1];
    const current = sorted[index];
    if (previous && current && current.start < previous.end) {
      return 'Aralıklar örtüşmemeli.';
    }
  }

  const spill = options.previous?.open
    ? Math.max(0, ...options.previous.intervals.filter(endsNextDay).map((i) => toMinutes(i.end)))
    : 0;
  if (spill > 0 && sorted.some((i) => i.start < spill)) {
    return 'Önceki günden taşan saatlerle örtüşüyor.';
  }

  return undefined;
}

/** Haftanın günleri için hata; önceki gün pazartesiden pazara döner. */
export function weekDayError(
  days: readonly DayDraft[],
  index: number,
  latestNextDayEnd?: string,
): string | undefined {
  const day = days[index];
  if (!day) {
    return undefined;
  }

  const previous = days[(index + days.length - 1) % days.length];
  return dayError(day, { latestNextDayEnd, previous });
}

/** Kaydetmeden önce: haftanın herhangi bir gününde hata var mı. */
export function hasWeekError(days: readonly DayDraft[], latestNextDayEnd?: string): boolean {
  return days.some((_, index) => weekDayError(days, index, latestNextDayEnd) !== undefined);
}

/** "10:00–13:00, 14:00–20:00" */
export function formatIntervals(intervals: readonly IntervalDraft[]): string {
  return intervals.map((i) => `${i.start}–${i.end}`).join(', ');
}

export interface OverrideGroup {
  ids: string[];
  fromDate: string;
  toDate: string;
  dayCount: number;
  override: WorkingHoursOverride;
}

const sameRule = (a: WorkingHoursOverride, b: WorkingHoursOverride) =>
  a.kind === b.kind &&
  a.isClosed === b.isClosed &&
  (a.note ?? '') === (b.note ?? '') &&
  formatIntervals(a.intervals ?? []) === formatIntervals(b.intervals ?? []);

/**
 * Sunucu çok günlük kapanışı gün gün saklar; liste ardışık ve aynı kuraldaki günleri tek satırda gösterir
 * ("Ramazan Bayramı · 3 gün", kabul kriteri 6). Tarih sırasına göre.
 */
export function groupOverrides(items: readonly WorkingHoursOverride[]): OverrideGroup[] {
  const sorted = [...items].sort((a, b) => a.date.localeCompare(b.date));
  const groups: OverrideGroup[] = [];
  for (const item of sorted) {
    const last = groups.at(-1);
    if (last && daysBetween(last.toDate, item.date) === 1 && sameRule(last.override, item)) {
      last.ids.push(item.id);
      last.toDate = item.date;
      last.dayCount += 1;
    } else {
      groups.push({
        ids: [item.id],
        fromDate: item.date,
        toDate: item.date,
        dayCount: 1,
        override: item,
      });
    }
  }

  return groups;
}

/** Sağdaki tür etiketi: "Resmi tatil · kapalı", "Kapalı", "Özel saat", "Ek açılış". */
export function overrideKindLabel(override: WorkingHoursOverride): string {
  switch (override.kind) {
    case 'Holiday':
      return override.isClosed ? 'Resmi tatil · kapalı' : 'Resmi tatil · özel saat';
    case 'Closure':
      return 'Kapalı';
    case 'ShortDay':
      return 'Özel saat';
    case 'ExtraOpening':
      return 'Ek açılış';
  }
}

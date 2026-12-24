import { formatCount, formatDate } from '@omvila/ui-web/format';
import type { BadgeTone } from '@omvila/ui-web/panel';
import type { TrialCampaign, TrialCampaignList } from './api';

export const campaignStatus: Record<TrialCampaign['status'], { label: string; tone: BadgeTone }> = {
  Planned: { label: 'Planlandı', tone: 'bilgi' },
  Active: { label: 'Sürüyor', tone: 'basari' },
  Ended: { label: 'Bitti', tone: 'notr' },
};

/** "1 – 31 Mart 2027", "26 Aralık 2026 – 31 Ocak 2027"; ortak ay ve yıl bir kez yazılır. */
export function campaignDates({
  startsOn,
  endsOn,
}: Pick<TrialCampaign, 'startsOn' | 'endsOn'>): string {
  const end = `${formatDate(endsOn, 'dayMonth')} ${endsOn.slice(0, 4)}`;
  if (startsOn === endsOn) return end;
  if (startsOn.slice(0, 7) === endsOn.slice(0, 7)) {
    return `${String(Number(startsOn.slice(8)))} – ${end}`;
  }
  const start = formatDate(startsOn, 'dayMonth');
  return startsOn.slice(0, 4) === endsOn.slice(0, 4)
    ? `${start} – ${end}`
    : `${start} ${startsOn.slice(0, 4)} – ${end}`;
}

/** Kampanya yokken uygulanan deneme: "14 gün ve 200 SMS"; hediye tanımlı değilse yalnız süre. */
export function standardTrial(
  list: Pick<TrialCampaignList, 'standardTrialDays' | 'standardTrialCredits'>,
): string {
  const days = `${formatCount(list.standardTrialDays)} gün`;
  return list.standardTrialCredits
    ? `${days} ve ${formatCount(list.standardTrialCredits)} SMS`
    : days;
}

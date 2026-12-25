import { formatCount, formatDate, formatTime, withTimeSuffix } from '@omvila/ui-web/format';
import { toBranchDate } from '@omvila/ui-web/time';
import { platformTimeZone } from '@/app/config';
import type { BrandDetail } from './labels';

/** PMarkaDetayAskida şeridi: "Panel, OMVILA İşletme ve online rezervasyon 20 Kasım 14:10'dan beri kapalı." */
export function suspendedSinceText(suspendedUtc: string): string {
  const day = formatDate(toBranchDate(new Date(suspendedUtc), platformTimeZone), 'dayMonth');
  const time = withTimeSuffix(formatTime(suspendedUtc, platformTimeZone), 'ablative');
  return `Panel, OMVILA İşletme ve online rezervasyon ${day} ${time} beri kapalı.`;
}

/** PMarkaDetayAskiyaAl uyarısı; sayısı sıfır olan cümle yazılmaz. */
export function suspendImpactText(impact: BrandDetail['suspensionImpact']): string {
  const upcoming = impact?.upcomingAppointmentCount ?? 0;
  const pending = impact?.pendingAppointmentCount ?? 0;
  return [
    upcoming > 0 ? `Yaklaşan ${formatCount(upcoming)} randevu ve hatırlatmaları sürer.` : null,
    pending > 0
      ? `Onay veya kapora bekleyen ${formatCount(pending)} talep, süresi dolunca iptal olur.`
      : null,
    'Abonelik süresi durur.',
  ]
    .filter(Boolean)
    .join(' ');
}

/** PMarkaDetayYenidenAc bilgisi: deneme günü, işaretlenecek randevu ve e-posta yalnız varsa yazılır. */
export function reopenImpactText(brand: BrandDetail): string {
  const { status, trialDaysLeft } = brand.subscription;
  const unmarked = brand.suspension?.unmarkedAppointmentCount ?? 0;
  const marks =
    unmarked > 0
      ? `Askıdayken saati geçen ${formatCount(unmarked)} randevuyu salon işaretler`
      : null;
  const email = brand.hasBrandEmail === false ? null : 'sahibe e-posta gider';
  const last = [marks, email].filter(Boolean).join('; ');
  return [
    status === 'Trialing' && trialDaysLeft !== null
      ? `Denemede yine ${formatCount(trialDaysLeft)} gün kalır.`
      : null,
    last ? `${last.charAt(0).toLocaleUpperCase('tr')}${last.slice(1)}.` : null,
  ]
    .filter(Boolean)
    .join(' ');
}

/** "5 gündür askıda"; aynı günse "bugün askıya alındı". */
export function suspendedForText(suspendedUtc: string, today: string): string {
  const from = toBranchDate(new Date(suspendedUtc), platformTimeZone);
  const days = Math.round((Date.parse(today) - Date.parse(from)) / 86_400_000);
  return days > 0 ? `${formatCount(days)} gündür askıda` : 'bugün askıya alındı';
}

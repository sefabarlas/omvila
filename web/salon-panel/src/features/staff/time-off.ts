import { withGenitive } from '@omvila/ui-web/format';
import { toBranchDate } from '@omvila/ui-web/time';
import type { components } from '@omvila/api-client-ts';

type CalendarAppointment = components['schemas']['CalendarAppointment'];

// İzin uyarısı (salon-paneli/IzinEkle, T-44 (8)): izin kaydedilmeden önce seçili şubenin takviminden kişinin etkilenen
// randevuları sayılır; kayıttan sonra sunucunun yanıtı (bütün şubeler) esastır. Randevular iptal edilmez.

/** İzinle çakışabilecek, hâlâ yapılacak randevu durumları (durum-makinesi.md). */
const open: readonly CalendarAppointment['status'][] = [
  'Draft',
  'PendingApproval',
  'Confirmed',
  'CheckedIn',
];

/** Saatli izinde UTC aralığı; tüm gün izinde takvim sorgusunun günleri zaten izin günleridir. */
export interface TimeOffWindow {
  startUtc: string;
  endUtc: string;
}

/** Kişinin izinle çakışan açık randevu sayısı (bir randevunun birden çok kalemi tek sayılır). */
export function countAffected(
  appointments: readonly CalendarAppointment[],
  staffId: string,
  window?: TimeOffWindow,
): number {
  const hit = appointments.filter(
    (a) =>
      a.staffId === staffId &&
      open.includes(a.status) &&
      (!window || (a.startUtc < window.endUtc && a.endUtc > window.startUtc)),
  );
  return new Set(hit.map((a) => a.appointmentId)).size;
}

/**
 * Uyarı başlığı: "Bu tarihlerde Defne Kaya'nın 5 randevusu var."; ad sayı veya kısaltmayla bitiyorsa ek gelmez
 * ("Bu tarihlerde Salon 2 için 5 randevu var.").
 */
export function affectedTitle(fullName: string, count: number): string {
  const owner = withGenitive(fullName);
  return owner
    ? `Bu tarihlerde ${owner} ${String(count)} randevusu var.`
    : `Bu tarihlerde ${fullName} için ${String(count)} randevu var.`;
}

/** İzin bütün şubelerde geçerlidir: iki şubede "her iki şubede de", üç ve üstünde "bütün şubelerde"; tek şubede yok. */
export function branchScopeSentence(branchCount: number): string | null {
  if (branchCount < 2) {
    return null;
  }

  return branchCount === 2
    ? 'İzin her iki şubede de geçerlidir.'
    : 'İzin bütün şubelerde geçerlidir.';
}

/** Etkilenen randevulara bakış: ilk randevunun haftası, kişinin takviminde (/takvim?tarih&gorunum=hafta&personel). */
export function affectedCalendarSearch(
  appointments: readonly Pick<CalendarAppointment, 'startUtc'>[],
  staffId: string,
  timeZone: string,
  fallbackDate: string,
) {
  const first = [...appointments].sort((a, b) => a.startUtc.localeCompare(b.startUtc))[0];
  return {
    tarih: first ? toBranchDate(new Date(first.startUtc), timeZone) : fallbackDate,
    gorunum: 'hafta' as const,
    personel: staffId,
  };
}

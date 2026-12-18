import accountDeletionJson from '@content/hesap-silme.json';
import { dataController, fillLegalText } from './legal';
import type { LegalContent, LegalPart } from './legal';
import { site } from './site';
import type { SiteContent } from './site';

// Hesap silme (content/hesap-silme.json; Google Play hesap silme bağlantısı, docs/mimari/magaza-yayini.md § 8 R3).
// Süreler metne gömülmez, site.json'dan gelir (sureler-ve-ayarlar.md ile aynı değerler). {EPOSTA} destek adresidir.

export const accountDeletion = accountDeletionJson as LegalContent;

/** [3, 5, 10] → "3, 5 veya 10". */
export function choiceText(values: number[]): string {
  const parts = values.map(String);
  if (parts.length <= 1) return parts.join('');
  return `${parts.slice(0, -1).join(', ')} veya ${parts.at(-1) ?? ''}`;
}

export function accountDeletionValues(settings: SiteContent = site): Record<string, string> {
  return {
    SILME_GUNU: String(settings.deletionRequestDueDays),
    ARSIV_GUNU: String(settings.cancelledArchiveDays),
    ISLEM_YILLARI: choiceText(settings.transactionRetentionYearsOptions),
    KAYIT_YILI: String(settings.auditLogRetentionYears),
    MESAJ_GUNU: String(settings.outboxRetentionDays),
  };
}

export function fillAccountDeletionText(text: string, settings: SiteContent = site): LegalPart[] {
  return fillLegalText(
    text,
    { ...dataController(), email: settings.supportEmail },
    accountDeletionValues(settings),
  );
}

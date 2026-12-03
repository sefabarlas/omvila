import termsJson from '@content/kullanim-kosullari.json';
import { fillLegalText } from './legal';
import type { DataController, LegalContent, LegalPart } from './legal';
import { dataController } from './legal';
import { pricing } from './pricing';
import type { Pricing } from './pricing';
import { site } from './site';
import type { SiteContent } from './site';

// Kullanım koşulları (content/kullanim-kosullari.json; gerekçe ve varsayımlar: docs/hukuk/kullanim-kosullari-taslak.md).
// Süreler metne gömülmez: deneme ve gecikme süresi pricing.json'dan, salt okunurdan iptale gün site.json'dan gelir.

export const terms = termsJson as LegalContent;

export function termsValues(
  data: Pricing = pricing,
  settings: SiteContent = site,
): Record<string, string> {
  return {
    DENEME_GUNU: String(data.trialDays),
    GECIKME_GUNU: String(data.pastDueGraceDays),
    SALT_OKUNUR_GUNU: String(settings.readOnlyToCancelledDays),
  };
}

export function fillTermsText(text: string, who: DataController = dataController()): LegalPart[] {
  return fillLegalText(text, who, termsValues());
}

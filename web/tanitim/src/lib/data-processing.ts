import dataProcessingJson from '@content/veri-isleme-eki.json';
import { fillLegalText } from './legal';
import type { DataController, LegalContent, LegalPart } from './legal';
import { dataController } from './legal';
import { site } from './site';
import type { SiteContent } from './site';

// Veri işleme eki (content/veri-isleme-eki.json; gerekçe ve varsayımlar: docs/hukuk/veri-isleme-eki-taslak.md, H-07).
// Kullanım koşullarının parçasıdır; sürümü koşullarla aynıdır (scripts/check_legal_versions.py). Dışa aktarma süresi
// site.json'dan gelir; {EPOSTA} kullanım koşullarındaki gibi hizmet sağlayıcının adresidir.

export const dataProcessing = dataProcessingJson as LegalContent;

export function dataProcessingValues(settings: SiteContent = site): Record<string, string> {
  return { ARSIV_GUNU: String(settings.cancelledArchiveDays) };
}

export function fillDataProcessingText(
  text: string,
  who: DataController = dataController(),
): LegalPart[] {
  return fillLegalText(text, who, dataProcessingValues());
}

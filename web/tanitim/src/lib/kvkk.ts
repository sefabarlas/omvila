import kvkkJson from '@content/kvkk.json';
import { dataController, fillLegalText, versionText as legalVersionText } from './legal';
import type { DataController, LegalBlock, LegalContent, LegalSection } from './legal';

// KVKK aydınlatma metni (content/kvkk.json; taslak ve gerekçe: docs/hukuk/aydinlatma-taslak.md). Veri sorumlusunun kimliği
// depoda yazılmaz; derlemede ortamdan okunur (lib/legal.ts).

export type KvkkBlock = LegalBlock;
export type KvkkSection = LegalSection;
export type KvkkContent = LegalContent;
export type { DataController };
export { dataController };

export const kvkk = kvkkJson as KvkkContent;

/** Metin sürümü (yayım tarihi); "Haber al" onayıyla birlikte gönderilir (consentVersion). */
export const kvkkVersion = kvkk.version;

export type KvkkPart = { text: string } | { email: string };

/** {AD_SOYAD}, {ADRES} metne yerleşir; {EPOSTA} bağlantı olarak ayrı parça döner. */
export function fillText(text: string, who: DataController = dataController()): KvkkPart[] {
  return fillLegalText(text, who).map((part) => ('link' in part ? { text: part.link } : part));
}

/** Sürümü "3 Aralık 2026" biçiminde gösterir (takvim tarihi; saat dilimi yok). */
export function versionText(version: string = kvkkVersion): string {
  return legalVersionText(version);
}

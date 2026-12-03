import kvkkJson from '@content/kvkk.json';

// KVKK aydınlatma metni (content/kvkk.json; taslak ve gerekçe: docs/hukuk/aydinlatma-taslak.md). Veri sorumlusunun kimliği depoda
// yazılmaz; derlemede ortamdan okunur (statik çıktıya gömülür):
//   NEXT_PUBLIC_VERI_SORUMLUSU_AD      ad soyad (şirket kurulunca ticaret unvanı)
//   NEXT_PUBLIC_VERI_SORUMLUSU_ADRES   tebligat adresi
//   NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA  KVKK başvuru adresi
// Yoksa yerel geliştirme için demo değerleri (test ve canlı derlemede compose bunları zorunlu tutar).

export type KvkkBlock =
  { p: string } | { ul: string[] } | { table: { head: string[]; rows: string[][] } };

export interface KvkkSection {
  id: string;
  title: string;
  blocks: KvkkBlock[];
}

export interface KvkkContent {
  version: string;
  title: string;
  lead: string;
  sections: KvkkSection[];
}

export const kvkk = kvkkJson as KvkkContent;

/** Metin sürümü (yayım tarihi); "Haber al" onayıyla birlikte gönderilir (consentVersion). */
export const kvkkVersion = kvkk.version;

export interface DataController {
  name: string;
  address: string;
  email: string;
}

export function dataController(): DataController {
  return {
    name: process.env.NEXT_PUBLIC_VERI_SORUMLUSU_AD ?? 'Defne Kaya',
    address: process.env.NEXT_PUBLIC_VERI_SORUMLUSU_ADRES ?? 'Moda Caddesi No 1, Kadıköy, İstanbul',
    email: process.env.NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA ?? 'kvkk@omvila.com.tr',
  };
}

export type KvkkPart = { text: string } | { email: string };

/** {AD_SOYAD}, {ADRES} metne yerleşir; {EPOSTA} bağlantı olarak ayrı parça döner. */
export function fillText(text: string, who: DataController = dataController()): KvkkPart[] {
  const filled = text.replaceAll('{AD_SOYAD}', who.name).replaceAll('{ADRES}', who.address);
  return filled
    .split('{EPOSTA}')
    .flatMap((part, i): KvkkPart[] =>
      i === 0 ? [{ text: part }] : [{ email: who.email }, { text: part }],
    )
    .filter((part) => !('text' in part) || part.text.length > 0);
}

/** Sürümü "3 Aralık 2026" biçiminde gösterir (takvim tarihi; saat dilimi yok). */
export function versionText(version: string = kvkkVersion): string {
  const months = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];
  const [year, month, day] = version.split('-').map(Number);
  return `${String(day)} ${months[(month ?? 1) - 1] ?? ''} ${String(year)}`;
}

// Yasal metinlerin ortak biçimi (content/kvkk.json, content/kullanim-kosullari.json, content/hesap-silme.json) ve hizmet sağlayıcının kimliği.
// Kimlik depoda yazılmaz; derlemede ortamdan okunur (statik çıktıya gömülür):
//   NEXT_PUBLIC_VERI_SORUMLUSU_AD      ad soyad (şirket kurulunca ticaret unvanı)
//   NEXT_PUBLIC_VERI_SORUMLUSU_ADRES   tebligat adresi
//   NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA  başvuru ve iletişim e-postası
//   NEXT_PUBLIC_ILETISIM_TELEFON       iletişim telefonu (isteğe bağlı; boşsa İletişim sayfasında satır çıkmaz)
//   NEXT_PUBLIC_ILETISIM_VERGI         vergi dairesi ve numarası ya da MERSİS no (isteğe bağlı)
// Zorunlu üçü yoksa yerel geliştirme için demo değerleri (test ve canlı derlemede compose bunları zorunlu tutar).

export type LegalBlock =
  | { p: string }
  | { ul: string[] }
  | { ol: string[] }
  | { table: { head: string[]; rows: string[][] } };

export interface LegalSection {
  id: string;
  title: string;
  blocks: LegalBlock[];
}

export interface LegalContent {
  version: string;
  title: string;
  lead: string;
  sections: LegalSection[];
}

export interface DataController {
  name: string;
  address: string;
  email: string;
}

export interface Provider extends DataController {
  phone: string | undefined;
  taxId: string | undefined;
}

function optional(value: string | undefined): string | undefined {
  const trimmed = value?.trim() ?? '';
  return trimmed.length > 0 ? trimmed : undefined;
}

export function dataController(): DataController {
  return {
    name: process.env.NEXT_PUBLIC_VERI_SORUMLUSU_AD ?? 'Defne Kaya',
    address: process.env.NEXT_PUBLIC_VERI_SORUMLUSU_ADRES ?? 'Moda Caddesi No 1, Kadıköy, İstanbul',
    email: process.env.NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA ?? 'kvkk@omvila.com.tr',
  };
}

/** İletişim sayfasındaki hizmet sağlayıcı bilgileri (6563 sayılı Kanun md. 3). */
export function provider(): Provider {
  return {
    ...dataController(),
    phone: optional(process.env.NEXT_PUBLIC_ILETISIM_TELEFON),
    taxId: optional(process.env.NEXT_PUBLIC_ILETISIM_VERGI),
  };
}

export type LegalPart = { text: string } | { email: string } | { link: string; href: string };

/**
 * Metindeki alanları doldurur: {AD_SOYAD}, {ADRES} ve `values` içindeki {ANAHTAR}'lar metne yerleşir; {EPOSTA} e-posta
 * bağlantısı, `[metin](/yol/)` site içi bağlantı olarak ayrı parça döner.
 */
export function fillLegalText(
  text: string,
  who: DataController = dataController(),
  values: Record<string, string> = {},
): LegalPart[] {
  let filled = text.replaceAll('{AD_SOYAD}', who.name).replaceAll('{ADRES}', who.address);
  for (const [key, value] of Object.entries(values)) filled = filled.replaceAll(`{${key}}`, value);
  const parts: LegalPart[] = [];
  const pattern = /\{EPOSTA\}|\[([^\]]+)\]\((\/[^)\s]*)\)/g;
  let last = 0;
  for (const match of filled.matchAll(pattern)) {
    parts.push({ text: filled.slice(last, match.index) });
    if (match[0] === '{EPOSTA}') parts.push({ email: who.email });
    else parts.push({ link: match[1] ?? '', href: match[2] ?? '/' });
    last = match.index + match[0].length;
  }
  parts.push({ text: filled.slice(last) });
  return parts.filter((part) => !('text' in part) || part.text.length > 0);
}

/** Sürümü "3 Aralık 2026" biçiminde gösterir (takvim tarihi; saat dilimi yok). */
export function versionText(version: string): string {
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

import { readLightTokens } from './share-image';

/**
 * "Sitenize randevu butonu" (salon-paneli/AyarlarRezervasyon, yol haritası C5): salonun kendi web sitesine
 * yapıştırdığı HTML parçası. Satır içi stilli düz bir bağlantıdır; betik, çerçeve, çerez ve izleme yoktur, yalnız
 * salonun rezervasyon bağlantısını yeni sekmede açar (kural 2: keşif yok). Renkler semantik tokenların açık tema
 * değerlerinden okunur: buton salonun sitesinde panelin temasından bağımsız görünür. Seçimler kaydedilmez.
 */

export type SiteButtonVariant = 'petrol' | 'siyah' | 'kum';

export const siteButtonVariants: readonly { value: SiteButtonVariant; label: string }[] = [
  { value: 'petrol', label: 'Petrol' },
  { value: 'siyah', label: 'Siyah' },
  { value: 'kum', label: 'Kum' },
];

export const defaultSiteButtonLabel = 'Online randevu al';
export const siteButtonLabelMax = 30;

const variantTokens: Record<SiteButtonVariant, { background: string; color: string }> = {
  petrol: { background: 'marka', color: 'marka-ustu' },
  siyah: { background: 'metin', color: 'zemin-yukseltilmis' },
  kum: { background: 'blok-kum', color: 'blok-kum-metin' },
};

export interface SiteButtonColors {
  background: string;
  color: string;
}

export function readSiteButtonColors(
  variant: SiteButtonVariant,
  root: HTMLElement = document.documentElement,
): SiteButtonColors {
  return readLightTokens(variantTokens[variant], root);
}

export function normalizeSiteButtonLabel(label: string): string {
  const text = label.trim().replace(/\s+/g, ' ').slice(0, siteButtonLabelMax).trimEnd();
  return text === '' ? defaultSiteButtonLabel : text;
}

function escapeHtml(text: string): string {
  return text
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;');
}

/** Butonun satır içi stili; önizleme de aynı değerleri kullanır. */
export function siteButtonStyle(colors: SiteButtonColors): string {
  return [
    'display:inline-flex',
    'align-items:center',
    'gap:8px',
    'padding:12px 20px',
    'border-radius:12px',
    `background:${colors.background}`,
    `color:${colors.color}`,
    'font:700 16px/1.25 system-ui,sans-serif',
    'text-decoration:none',
  ].join(';');
}

/** Takvim simgesi (lucide calendar-plus), yazı rengini alır. */
const calendarIcon =
  '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" ' +
  'stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 2v4"/><path d="M16 2v4"/>' +
  '<rect width="18" height="18" x="3" y="4" rx="2"/><path d="M3 10h18"/><path d="M12 14v4"/><path d="M10 16h4"/></svg>';

export interface SiteButtonInput {
  url: string;
  label: string;
  colors: SiteButtonColors;
}

/** Tek satırlık HTML parçası. */
export function buildSiteButtonHtml({ url, label, colors }: SiteButtonInput): string {
  return (
    `<a href="${escapeHtml(url)}" target="_blank" rel="noopener" style="${siteButtonStyle(colors)};">` +
    `${calendarIcon}${escapeHtml(normalizeSiteButtonLabel(label))}</a>`
  );
}

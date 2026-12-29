import siteJson from '@content/site.json';

// Statik çıktı her ortamda aynıdır (ADR-0013, aynı imaj kuralı). Derlemede okunanlar ortamdan bağımsızdır:
//   NEXT_PUBLIC_SITE_URL   sitenin kanonik kökü (canonical, Open Graph, sitemap); imajda her ortam için canlı adres
//   NEXT_PUBLIC_NOINDEX    "true" ise arama motorlarına kapalı
// Salon paneli bağlantıları site içi yoldur (/giris, /kayit): imajdaki Caddy onları kapsayıcı ortamındaki PANEL_URL'ye
// yönlendirir. Yerel geliştirmede (Caddy yok) NEXT_PUBLIC_PANEL_URL verilirse bağlantı doğrudan oraya gider.

function trimSlash(url: string): string {
  return url.replace(/\/+$/, '');
}

export function siteUrl(): string {
  return trimSlash(process.env.NEXT_PUBLIC_SITE_URL ?? 'http://localhost:3001');
}

/** Salon panelinin kökü; imajda boş (bağlantılar site içi, Caddy yönlendirir). */
export function panelUrl(): string {
  return trimSlash(process.env.NEXT_PUBLIC_PANEL_URL ?? '');
}

export function signInUrl(): string {
  return `${panelUrl()}/giris`;
}

export function signUpUrl(): string {
  return `${panelUrl()}/kayit`;
}

export function noIndex(): boolean {
  return process.env.NEXT_PUBLIC_NOINDEX === 'true';
}

export interface SiteContent {
  copyrightYear: number;
  reminderOffsetsMinutes: number[];
  waitlistOfferHoldMinutes: number;
  galleryPhotosMax: number;
  /** Salonun seçebildiği havale süreleri (TransferWindowMinutes). */
  transferWindowMinutesOptions: number[];
  /** Salt okunur abonelik bu kadar gün sonra iptal olur (ReadOnlyToCancelledDays). */
  readOnlyToCancelledDays: number;
  /** Destek ve hesap silme başvuru adresi (uygulamalardaki OMVILA_SUPPORT_EMAIL ile aynı). */
  supportEmail: string;
  /** Silme talepleri bu kadar gün içinde sonuçlanır (DeletionRequestDueDays). */
  deletionRequestDueDays: number;
  /** İptal edilen (kapanan) işletmenin verileri bu kadar gün dışa aktarılabilir, sonra arşivlenir (CancelledArchiveDays). */
  cancelledArchiveDays: number;
  /** Salonun seçebildiği işlem kaydı saklama süreleri (TransactionRetentionYears). */
  transactionRetentionYearsOptions: number[];
  /** Güvenlik ve işlem kayıtları (AuditLogRetentionYears). */
  auditLogRetentionYears: number;
  /** Gönderilmiş mesajın telefonu ve metni bu kadar gün sonra silinir (OutboxRetentionDays). */
  outboxRetentionDays: number;
}

export const site: SiteContent = siteJson;

const words = ['', 'bir', 'iki', 'üç', 'dört', 'beş', 'altı', 'yedi', 'sekiz', 'dokuz', 'on'];

function count(n: number, unit: string): string {
  return `${words[n] ?? String(n)} ${unit}`;
}

/** 1440 → "bir gün", 120 → "iki saat", 30 → "30 dakika". */
export function offsetText(minutes: number): string {
  if (minutes % 1440 === 0) return count(minutes / 1440, 'gün');
  if (minutes % 60 === 0) return count(minutes / 60, 'saat');
  return `${String(minutes)} dakika`;
}

/** [1440, 120] → "bir gün ve iki saat"; tek değerde yalnız o. */
export function reminderText(offsets: number[] = site.reminderOffsetsMinutes): string {
  const parts = offsets.map(offsetText);
  if (parts.length <= 1) return parts.join('');
  return `${parts.slice(0, -1).join(', ')} ve ${parts.at(-1) ?? ''}`;
}

/** [60, 120, 240] → "1, 2 ya da 4 saat": salonun seçebildiği havale süreleri. */
export function transferWindowText(options: number[] = site.transferWindowMinutesOptions): string {
  const hours = options.map((minutes) => String(minutes / 60));
  if (hours.length <= 1) return `${hours.join('')} saat`;
  return `${hours.slice(0, -1).join(', ')} ya da ${hours.at(-1) ?? ''} saat`;
}

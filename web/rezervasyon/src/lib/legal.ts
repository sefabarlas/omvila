// Müşteri aydınlatma metni (KVKK). Metin salonundur: rezervasyon sayfasında /{slug}/aydinlatma (publicGetPrivacyNotice)
// gösterilir; yürürlükteki sürüm salon kartında gelir (PublicBrand.privacyNoticeVersion) ve randevu ve bekleme
// isteğinde `privacyNoticeVersion` olarak gönderilir (T-154).
import type { PublicBrand } from './brand';
import { fallbackPrivacyNoticeVersion } from './runtime-config';

/** Salonun aydınlatma metni sayfası. */
export function privacyNoticePath(slug: string): string {
  return `/${slug}/aydinlatma`;
}

/** Salonun yürürlükteki aydınlatma metni sürümü. */
export function privacyNoticeVersionOf(brand: Pick<PublicBrand, 'privacyNoticeVersion'>): string {
  // Eski API sürümü sürümü göndermezse (alan isteğe bağlı) ayardaki değer.
  return brand.privacyNoticeVersion ?? fallbackPrivacyNoticeVersion();
}

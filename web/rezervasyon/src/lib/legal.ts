// Müşteri aydınlatma metni (KVKK). Metin salonundur: rezervasyon sayfasında /{slug}/aydinlatma (publicGetPrivacyNotice)
// gösterilir; yürürlükteki sürüm salon kartında gelir (PublicBrand.privacyNoticeVersion) ve randevu ve bekleme
// isteğinde `privacyNoticeVersion` olarak gönderilir (T-154).
import type { PublicBrand } from './brand';

/** Salonun aydınlatma metni sayfası. */
export function privacyNoticePath(slug: string): string {
  return `/${slug}/aydinlatma`;
}

/** Eski API sürümü sürümü göndermezse (alan isteğe bağlı) kullanılan değer; en çok 20 karakter. */
const fallbackVersion: string = process.env.NEXT_PUBLIC_PRIVACY_NOTICE_VERSION ?? 'musteri-v1';

/** Salonun yürürlükteki aydınlatma metni sürümü. */
export function privacyNoticeVersionOf(brand: Pick<PublicBrand, 'privacyNoticeVersion'>): string {
  return brand.privacyNoticeVersion ?? fallbackVersion;
}

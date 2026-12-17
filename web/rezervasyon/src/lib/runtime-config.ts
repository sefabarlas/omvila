import { browserRuntimeConfig, firstUrl, type RuntimeConfig } from '@omvila/ui-web/runtime-config';

// Çalışma zamanı ayarı (ADR-0013, aynı imaj kuralı). Değişkenler sunucu tarafıdır, `NEXT_PUBLIC_` öneki yok: Next onları
// derlemede gömmez, standalone sunucu her açılışta kapsayıcı ortamından okur.
//   API_URL                 API kökü (sunucu ve tarayıcı)
//   SITE_URL                sayfanın kendi kökü (Open Graph bağlantıları; yalnız sunucu)
//   PRIVACY_NOTICE_VERSION  salon kartı sürüm göndermezse aydınlatma metni sürümü (isteğe bağlı)
// Tarayıcı payını kök düzen nonce'lu satır içi betikle verir (browserConfig, layout.tsx). Yoksa yerel geliştirme.

function onServer(): boolean {
  return typeof window === 'undefined';
}

/** API kökü: sunucuda API_URL, tarayıcıda kök düzenin verdiği ayar; yoksa Prism mock. */
export function apiBaseUrl(): string {
  return firstUrl(
    'http://localhost:4010',
    onServer() ? process.env.API_URL : browserRuntimeConfig().apiUrl,
  );
}

/** Sayfanın kendi kökü (yalnız sunucu: metadata). */
export function siteUrl(): string {
  return firstUrl('http://localhost:3000', process.env.SITE_URL);
}

/** Salon kartı aydınlatma metni sürümü göndermezse kullanılan değer; en çok 20 karakter. */
export function fallbackPrivacyNoticeVersion(): string {
  const configured = onServer()
    ? process.env.PRIVACY_NOTICE_VERSION
    : browserRuntimeConfig().privacyNoticeVersion;
  const trimmed = configured?.trim() ?? '';
  return trimmed.length > 0 ? trimmed : 'musteri-v1';
}

/** Tarayıcıya giden pay (sunucuda, kök düzen için). */
export function browserConfig(): RuntimeConfig {
  return {
    apiUrl: apiBaseUrl(),
    privacyNoticeVersion: process.env.PRIVACY_NOTICE_VERSION?.trim(),
  };
}

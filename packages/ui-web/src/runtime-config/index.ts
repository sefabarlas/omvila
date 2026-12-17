// Web yüzeylerinin çalışma zamanı ayarı (ADR-0013, aynı imaj kuralı). İmaj ortamdan bağımsızdır; ortama bağlı değerler
// tarayıcıya `window.__OMVILA_CONFIG__` olarak gelir:
//   - paneller: imajdaki Caddy'nin kapsayıcı ortamından ürettiği /config.js (index.html uygulamadan önce yükler);
//   - rezervasyon: kök düzenin nonce'lu satır içi betiği (sunucu tarafı ortam değişkenlerinden).
// Ayar yoksa (yerel geliştirme, birim testleri) çağıranın verdiği yedeğe düşülür.

export interface RuntimeConfig {
  /** API kökü, sonda `/` yok (ör. https://api.omvila.com.tr). */
  apiUrl?: string | undefined;
  /** Rezervasyon: salon kartı sürüm göndermezse kullanılan aydınlatma metni sürümü. */
  privacyNoticeVersion?: string | undefined;
}

declare global {
  interface Window {
    __OMVILA_CONFIG__?: RuntimeConfig;
  }
}

/** Tarayıcıdaki çalışma zamanı ayarı; sunucuda veya ayar yüklenmemişse boş. */
export function browserRuntimeConfig(): RuntimeConfig {
  if (typeof window === 'undefined') return {};
  return window.__OMVILA_CONFIG__ ?? {};
}

/** İlk dolu değer, sondaki `/` atılmış; hiçbiri dolu değilse `fallback`. */
export function firstUrl(fallback: string, ...candidates: (string | undefined)[]): string {
  const value = candidates.map((c) => c?.trim()).find((c) => c !== undefined && c.length > 0);
  return (value ?? fallback).replace(/\/+$/, '');
}

/**
 * Ayarı tarayıcıya veren satır içi betiğin metni. JSON içinde `< > & '` \u kaçışıyla yazılır: `</script>` betiği
 * kapatamaz, React'in metin kaçışı betiği bozmaz. Boş alanlar yazılmaz.
 */
export function runtimeConfigScript(config: RuntimeConfig): string {
  const defined = Object.fromEntries(
    Object.entries(config).filter(([, value]) => typeof value === 'string' && value.length > 0),
  );
  return `window.__OMVILA_CONFIG__=${JSON.stringify(defined).replace(
    /[<>&']/g,
    (c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, '0')}`,
  )}`;
}

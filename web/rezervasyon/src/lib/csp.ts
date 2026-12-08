// İstek başına nonce'lu betik politikası (A3 bulgu 19; docs/mimari/test-ortami.md § Güvenlik başlıkları).
// Kenar Caddy ortak politikayı (default-src, img-src, connect-src, frame-ancestors…) ayrı başlıkla verir ve satır içine
// izin verir; tarayıcı iki politikayı kesiştirir. Bu politika betikleri daraltır: yalnız bu isteğin nonce'unu taşıyan
// betik ve onun yüklediği betikler ('strict-dynamic') çalışır. Next nonce'u istek başlığındaki bu politikadan okur ve
// kendi betiklerine yazar; sayfalar bu yüzden dinamik çizilir.

/** Nonce'u taşıyan istek başlığı (proxy yazar; kök düzen satır içi tema betiğine verir). */
export const nonceHeader = 'x-nonce';

/** Kriptografik rastgele 128 bit, base64. */
export function createNonce(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(16));
  return btoa(String.fromCharCode(...bytes));
}

/** Betik politikası. Geliştirmede React hata ayıklaması eval kullanır ('unsafe-eval' yalnız orada). */
export function scriptPolicy(nonce: string, development: boolean): string {
  const scripts = [
    `'nonce-${nonce}'`,
    "'strict-dynamic'",
    ...(development ? ["'unsafe-eval'"] : []),
  ];
  return `script-src ${scripts.join(' ')}; object-src 'none'; base-uri 'self'`;
}

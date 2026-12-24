import { createPublicClient, unwrap } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import { firstUrl, type RuntimeConfig } from '@omvila/ui-web/runtime-config';
import { kvkkVersion } from './kvkk';

let configured: string | undefined;

/**
 * API kökü (ADR-0013, aynı imaj kuralı): site statiktir ve her ortamda aynıdır; kök, imajdaki Caddy'nin kapsayıcı
 * ortamından ürettiği /config.json'dan okunur. Yerel geliştirmede public/config.json boştur: NEXT_PUBLIC_API_URL, o da
 * yoksa Prism mock (pnpm --filter @omvila/contracts mock). Ayar okunamazsa hata fırlatılır (form genel hatayı gösterir,
 * yeniden denenir); başarılı okuma sayfa boyunca saklanır.
 */
export async function apiBaseUrl(): Promise<string> {
  if (configured !== undefined) return configured;
  // eslint-disable-next-line no-restricted-globals -- API çağrısı değil: aynı kökenden ayar dosyası (ADR-0013).
  const response = await fetch('/config.json', { cache: 'no-cache' });
  if (!response.ok) throw new Error(`/config.json ${String(response.status)}`);
  const config = (await response.json()) as RuntimeConfig;
  configured = firstUrl('http://localhost:4010', config.apiUrl, process.env.NEXT_PUBLIC_API_URL);
  return configured;
}

/**
 * "Haber al" (publicCreateLaunchNotification, T-153). Onayın ispatı için gösterilen metnin sürümü de gider (consentVersion).
 * Idempotency-Key'i istemci sarmalayıcısı her denemede üretir.
 * Hata yanıtında ApiProblem fırlatır.
 */
export async function createLaunchNotification(email: string, consent: boolean): Promise<void> {
  await unwrap(
    createPublicClient({ baseUrl: await apiBaseUrl() }).POST(
      '/api/v1/public/launch-notifications',
      {
        body: { email, consent, consentVersion: kvkkVersion },
      },
    ),
  );
}

export type TrialOffer = components['schemas']['PublicTrialOffer'];

/** Bugün kaydolana verilen deneme (publicGetTrialOffer, T-188). Hata yanıtında ApiProblem fırlatır. */
export async function fetchTrialOffer(): Promise<TrialOffer> {
  return unwrap(
    createPublicClient({ baseUrl: await apiBaseUrl() }).GET('/api/v1/public/trial-offer'),
  );
}

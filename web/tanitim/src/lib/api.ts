import { createPublicClient, unwrap } from '@omvila/api-client-ts';
import { kvkkVersion } from './kvkk';

/** API kökü: NEXT_PUBLIC_API_URL (derlemede gömülür), yoksa Prism mock (pnpm --filter @omvila/contracts mock). */
export function apiBaseUrl(): string {
  return (process.env.NEXT_PUBLIC_API_URL ?? 'http://localhost:4010').replace(/\/+$/, '');
}

/**
 * "Haber al" (publicCreateLaunchNotification, T-153). Onayın ispatı için gösterilen metnin sürümü de gider (consentVersion).
 * Idempotency-Key'i istemci sarmalayıcısı her denemede üretir.
 * Hata yanıtında ApiProblem fırlatır.
 */
export async function createLaunchNotification(email: string, consent: boolean): Promise<void> {
  await unwrap(
    createPublicClient({ baseUrl: apiBaseUrl() }).POST('/api/v1/public/launch-notifications', {
      body: { email, consent, consentVersion: kvkkVersion },
    }),
  );
}

import { createAdminClient } from '@omvila/api-client-ts';
import type { components } from '@omvila/api-client-ts';
import { auth } from './auth';

export type AdminSession = components['schemas']['AdminSession'];
export type AdminPermission = components['schemas']['AdminPermission'];

/** API kökü: VITE_API_URL, yoksa Prism mock (pnpm --filter @omvila/contracts mock). */
export const apiBaseUrl: string =
  (import.meta.env.VITE_API_URL as string | undefined) ?? 'http://localhost:4010';

const webHeaders = { 'X-Client-Type': 'web', 'X-Requested-With': 'XMLHttpRequest' };

/** Yenileme çereziyle yeni erişim jetonu (sunucu çerezi döndürür); başarısızsa oturum yoktur. */
export async function refreshAccessToken(
  fetcher?: (request: Request) => Promise<Response>,
): Promise<boolean> {
  const client = createAdminClient({
    baseUrl: apiBaseUrl,
    headers: webHeaders,
    credentials: 'include',
    ...(fetcher ? { fetch: fetcher } : {}),
  });
  try {
    const { data } = await client.POST('/api/v1/admin/auth/refresh', {});
    auth.setToken(data?.accessToken ?? null);
    return data !== undefined;
  } catch {
    // Ağ hatası: oturum açılamadı sayılır (giriş ekranı gösterilir).
    auth.clear();
    return false;
  }
}

export function createApi(fetcher?: (request: Request) => Promise<Response>) {
  return createAdminClient({
    baseUrl: apiBaseUrl,
    headers: webHeaders,
    credentials: 'include',
    getAccessToken: auth.getToken,
    refreshAccessToken: () => refreshAccessToken(fetcher),
    ...(fetcher ? { fetch: fetcher } : {}),
  });
}

export type Api = ReturnType<typeof createApi>;

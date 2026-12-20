import type { Page } from '@playwright/test';

export const api = `http://localhost:${process.env.E2E_API_PORT ?? '4010'}/api/v1/admin`;

export const json = (body: unknown, status = 200) => ({
  status,
  contentType: 'application/json',
  // Tarayıcıdan Prism'e çapraz köken istekleri (çerezli; A3 bulgu 16); yanıtı test verdiğinde CORS başlıkları da gerekir.
  headers: {
    'Access-Control-Allow-Origin': 'http://localhost:5181',
    'Access-Control-Allow-Credentials': 'true',
  },
  body: JSON.stringify(body),
});

/** Yenileme çerezi yok: giriş ekranı açılır (varsayılan: Prism yenileme örneğiyle oturum açık). */
export async function signedOut(page: Page) {
  await page.route(`${api}/auth/refresh`, (route) =>
    route.request().method() === 'OPTIONS'
      ? route.fallback()
      : route.fulfill(json({ code: 'unauthorized' }, 401)),
  );
}

/** Belirli GET yanıtını verir (geri kalan istekler Prism'e). */
export async function respond(page: Page, path: string, body: unknown) {
  await page.route(`${api}${path}`, (route) =>
    route.request().method() === 'GET' ? route.fulfill(json(body)) : route.fallback(),
  );
}

/** Oturum rolünü değiştirir (Prism örneği Destek). */
export async function asAdmin(page: Page) {
  await respond(page, '/session', {
    user: {
      id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa102',
      fullName: 'Deniz Yılmaz',
      phoneMasked: '0555 *** ** 01',
    },
    role: 'PlatformAdmin',
    permissions: [
      'platform.brands.view',
      'platform.brands.manage',
      'platform.payments.match',
      'platform.sms-senders.decide',
      'platform.credits.grant',
      'platform.plans.view',
      'platform.plans.manage',
      'platform.billing.manage',
      'platform.audit.view',
      'platform.audit.export',
      'platform.app-versions.view',
      'platform.app-versions.manage',
    ],
    pendingApprovalCount: 7,
  });
}

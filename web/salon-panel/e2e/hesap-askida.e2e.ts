import { expect, test } from '@playwright/test';
import { calendarDemo } from './calendar-demo';
import { sessionAs } from './support';

const manage = 'http://localhost:4010/api/v1/manage';

// Dilim 13 KK1, KK11 (T-189): panel açıkken marka askıya alınır; ilk 403 brand_suspended yanıtında askı ekranı gelir,
// yeniden açılınca panel yeni giriş istemeden çalışır. Bütün uçların kapandığı api BrandSuspensionTests'tedir.
test('panel açıkken askı ve yeniden açılma: giriş istenmez', async ({ page }) => {
  let suspended = false;
  await calendarDemo(page);
  await sessionAs(page, (session) =>
    suspended
      ? {
          brand: { ...(session.brand as object), status: 'Suspended' },
          membership: { role: 'Staff', branchIds: [], staffId: null },
          suspension: { suspendedUtc: '2026-11-20T11:10:00Z' },
        }
      : { suspension: null },
  );
  await page.route(`${manage}/**`, async (route) => {
    const path = new URL(route.request().url()).pathname;
    const open = /\/manage\/(session|auth\/.*)$/.test(path);
    if (!suspended || open || route.request().method() === 'OPTIONS') {
      await route.fallback();
      return;
    }
    await route.fulfill({
      status: 403,
      contentType: 'application/problem+json',
      headers: {
        'Access-Control-Allow-Origin': 'http://localhost:5180',
        'Access-Control-Allow-Credentials': 'true',
      },
      body: JSON.stringify({
        type: 'about:blank',
        title: 'brand_suspended',
        status: 403,
        code: 'brand_suspended',
      }),
    });
  });
  await page.goto('/takvim');
  await expect(page.getByRole('region', { name: 'Günlük takvim' })).toBeVisible();

  suspended = true;
  await page.getByRole('link', { name: 'Müşteriler', exact: true }).click();
  await expect(page.getByRole('heading', { name: 'İşletme hesabı askıda' })).toBeVisible();
  await expect(page.getByRole('link', { name: 'Müşteriler', exact: true })).toHaveCount(0);

  suspended = false;
  await page.getByRole('button', { name: 'Yeniden dene' }).click();
  await expect(page.getByRole('link', { name: 'Müşteriler', exact: true })).toBeVisible();
  await expect(page).not.toHaveURL(/giris/);
});

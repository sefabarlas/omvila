import { expect, test } from '@playwright/test';

// Menü, bölüme kaydırma ve salon paneli bağlantıları (web/tanitim/AGENTS.md § Kurallar).
test('masaüstü menüsü bölüme kaydırır ve panel adreslerine gider', async ({ page }) => {
  await page.goto('/');
  const menu = page.getByRole('navigation', { name: 'Ana menü' });
  await menu.getByRole('link', { name: 'Nasıl çalışır' }).click();
  await expect(page).toHaveURL(/#nasil-calisir$/);
  await expect(
    page.getByRole('heading', { name: 'Kapora doğrudan sizin hesabınıza geçer' }),
  ).toBeInViewport();

  await expect(page.getByRole('banner').getByRole('link', { name: 'Giriş yap' })).toHaveAttribute(
    'href',
    'https://salon.example.test/giris',
  );
  await expect(
    page.getByRole('banner').getByRole('link', { name: 'Ücretsiz dene' }),
  ).toHaveAttribute('href', 'https://salon.example.test/kayit');

  await menu.getByRole('link', { name: 'Sık sorulanlar' }).click();
  await expect(page).toHaveURL(/\/fiyatlar\/#sss$/);
  await expect(page.getByRole('heading', { name: 'Deneme bitince ne olur?' })).toBeVisible();
});

test('mobilde menü butonu açılır listeyi gösterir', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/');
  await expect(page.getByRole('navigation', { name: 'Ana menü' })).toBeHidden();
  await page.getByRole('button', { name: 'Menüyü aç' }).click();
  const menu = page.getByRole('navigation', { name: 'Menü', exact: true });
  await menu.getByRole('link', { name: 'Fiyatlar' }).click();
  await expect(
    page.getByRole('heading', { level: 1, name: 'İşletmenize göre plan' }),
  ).toBeVisible();
  await expect(menu).toBeHidden();
});

test('alt bilgideki yasal bağlantılar kendi sayfalarına gider', async ({ page }) => {
  for (const [name, heading] of [
    ['KVKK aydınlatma metni', 'KVKK aydınlatma metni'],
    ['Kullanım koşulları', 'Kullanım koşulları'],
    ['Veri işleme eki', 'Veri işleme eki'],
    ['Hesap silme', 'Hesap silme'],
    ['İletişim', 'İletişim'],
  ] as const) {
    await page.goto('/');
    await page.getByRole('contentinfo').getByRole('link', { name }).click();
    await expect(page.getByRole('heading', { level: 1, name: heading })).toBeVisible();
    await expect(page.getByText('Bu sayfa hazırlanıyor.')).toHaveCount(0);
  }
});

test('Fiyatlar ↔ Ana sayfa geçişinde üst menü yerinde kalır, bölümler kaydırınca belirir', async ({
  page,
}) => {
  await page.goto('/');
  // Motion bağlanınca html[data-reveal] konur; ondan önce kaydırmak gözlemciyi ıskalar.
  await expect(page.locator('html')).toHaveAttribute('data-reveal', 'on');
  const banner = page.getByRole('banner');
  await page.mouse.wheel(0, 1600);
  await expect(banner).toBeInViewport();
  const card = page.locator('#ozellikler li').first();
  await card.scrollIntoViewIfNeeded();
  await expect(card).toHaveAttribute('data-shown', '');
  await expect(card).toHaveCSS('opacity', '1');
  await page
    .getByRole('navigation', { name: 'Ana menü' })
    .getByRole('link', { name: 'Fiyatlar' })
    .click();
  await expect(
    page.getByRole('heading', { level: 1, name: 'İşletmenize göre plan' }),
  ).toBeVisible();
  await expect(banner).toBeInViewport();
});

test('hareket azaltılmışsa hiçbir bölüm gizlenmez', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.goto('/');
  await expect(page.locator('html')).not.toHaveAttribute('data-reveal', /.*/);
  await expect(page.locator('#nasil-calisir li').last()).toHaveCSS('opacity', '1');
});

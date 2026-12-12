import { expect, type Page, test } from '@playwright/test';
import { rolesDemo, staffDemo } from './access-demo';
import { customersDemo, demoCustomerId } from './customers-demo';
import { signedOut } from './support';

// Dilim 10 kabul kriteri 9: OMVILA İşletme'nin "Bu işlem salon panelinden yapılır" dediği panel sayfaları telefon
// tarayıcısında (375 px) kullanılabilir: yatay taşma yok, işlemin düğmesi ekranda ve tıklanabilir. Panelin geri kalanı
// telefona uyarlanmaz. Tasarım: salon-paneli/Telefon* (599 px ve altı).
test.use({ viewport: { width: 375, height: 812 } });

async function usable(page: Page, name: string, fullPage = true) {
  // Çekmece açıkken görüntü yalnız ekran (tam sayfa çekimde sabit öğeler kaydırma yerinde kalır).
  await page.screenshot({ path: `e2e-results/ekranlar/telefon-${name}.png`, fullPage });
  const width = await page.evaluate(() => document.documentElement.scrollWidth);
  const widest = await page.evaluate(() => {
    const wide = [...document.querySelectorAll('body *')].filter(
      (e) => e.getBoundingClientRect().right > 375,
    );
    return wide.length === 0 ? '' : wide[wide.length - 1]?.outerHTML.slice(0, 120);
  });
  expect(width, `${name}: yatay taşma ${widest ?? ''}`).toBeLessThanOrEqual(375);
}

async function reachable(page: Page, name: string | RegExp) {
  const button = page.getByRole('button', { name }).first();
  await button.scrollIntoViewIfNeeded();
  await expect(button).toBeInViewport({ ratio: 1 });
  await expect(button).toBeEnabled();
}

test('giriş', async ({ page }) => {
  await signedOut(page);
  await page.goto('/giris');
  await reachable(page, /kod/i);
  await usable(page, 'giris');
});

test('kenar menü çekmecede açılır, seçince kapanır', async ({ page }) => {
  await customersDemo(page);
  await page.goto('/ayarlar/kvkk');
  const nav = page.getByRole('navigation', { name: 'Ana menü' });
  await expect(nav).toBeHidden();
  await page.getByRole('button', { name: 'Menüyü aç' }).click();
  await expect(nav).toBeInViewport();
  await usable(page, 'menu', false);
  await nav.getByRole('link', { name: 'Müşteriler' }).click();
  await expect(page).toHaveURL(/\/musteriler/);
  await expect(nav).toBeHidden();
  await page.getByRole('button', { name: 'Menüyü aç' }).click();
  await page.keyboard.press('Escape');
  await expect(nav).toBeHidden();
  await expect(page.getByRole('button', { name: 'Menüyü aç' })).toBeFocused();
});

test('müşteriler: CSV içe ve dışa aktarma', async ({ page }) => {
  await customersDemo(page);
  await page.goto('/musteriler/');
  await reachable(page, 'İçe aktar');
  await reachable(page, 'Dışa aktar');
  await usable(page, 'musteriler');
});

test('müşteri kartı: birleştir ve KVKK silme talebi', async ({ page }) => {
  await customersDemo(page);
  await page.goto(`/musteriler/${demoCustomerId}`);
  await reachable(page, 'Başka kayıtla birleştir');
  await reachable(page, 'KVKK silme talebi');
  await usable(page, 'musteri-karti');
});

test('KVKK ve veri: dışa aktarma', async ({ page }) => {
  // KVKK ve veri customer.kvkk ister (sahip oturumu; Prism örneği bu izni vermez).
  await customersDemo(page);
  await page.goto('/ayarlar/kvkk');
  await reachable(page, 'Dışa aktarma iste');
  await usable(page, 'kvkk');
});

test('roller ve yetkiler', async ({ page }) => {
  await rolesDemo(page);
  await page.goto('/ayarlar/roller');
  await reachable(page, 'Deniz Kara: düzenle');
  await usable(page, 'roller');
});

test('şube ekleme', async ({ page }) => {
  await page.goto('/ayarlar/sube');
  await reachable(page, 'Şube ekle');
  await reachable(page, 'Değişiklikleri kaydet');
  await usable(page, 'sube');
});

test('Google Takvim bağlantısı (Personel)', async ({ page }) => {
  await staffDemo(page);
  await page.goto('/personel');
  await expect(page.getByText('Google Takvim · bağlı')).toBeVisible();
  await reachable(page, 'Bağlantıyı kes');
  await usable(page, 'google-takvim');
});

test('koyu tema: menü ve müşteri kartı', async ({ page }) => {
  await page.emulateMedia({ colorScheme: 'dark' });
  await customersDemo(page);
  await page.goto(`/musteriler/${demoCustomerId}`);
  await reachable(page, 'Başka kayıtla birleştir');
  await usable(page, 'musteri-karti-koyu');
  await page.evaluate(() => {
    window.scrollTo(0, 0);
  });
  await page.getByRole('button', { name: 'Menüyü aç' }).click();
  await expect(page.getByRole('navigation', { name: 'Ana menü' })).toBeInViewport();
  await usable(page, 'menu-koyu', false);
});

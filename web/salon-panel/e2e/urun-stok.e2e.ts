import { expect, test } from '@playwright/test';
import { cashDemo } from './cash-demo';
import { productRoutes, productsDemo } from './products-demo';

// Dilim 11 KK2, KK3, KK8, KK9 ve KK14, panel tarafı: Kasa › Ürünler'den stok girişi (yan panel), sayım, ürün satışı (stok
// düşer) ve Kasa'da ürün satırından iade (stoka geri). Uçlar productsDemo'da durumlu (Prism durumsuz).
test('stok girişi → sayım → ürün sat, stok düşer (KK2, KK3, KK8, KK14)', async ({ page }) => {
  await productsDemo(page);
  await page.goto('/kasa');
  await page.getByRole('button', { name: 'Ürünler' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Ürünler' })).toBeVisible();
  const table = page.getByRole('table', { name: 'Ürünler' });

  await table.getByText('Nem maskesi 200 ml').click();
  const drawer = page.getByRole('dialog', { name: /barkod 8680001234574/ });
  await drawer.getByRole('button', { name: 'Stok girişi' }).click();
  const movement = page.getByRole('dialog', { name: 'Stok hareketi' });
  await movement.getByLabel('Adet').fill('6');
  await expect(movement.getByText(/2 → 8 adet/)).toBeVisible();
  await movement.getByRole('button', { name: /kaydet/i }).click();
  await expect(drawer.getByText('8 adet', { exact: true })).toBeVisible();
  await page.keyboard.press('Escape');

  await page.getByRole('button', { name: 'Stok sayımı' }).click();
  await page.getByLabel('Mor şampuan 300 ml sayılan adet').fill('2');
  await page.getByRole('button', { name: /sayımı kaydet/i }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Ürünler' })).toBeVisible();
  await expect(
    table.getByRole('row', { name: /Mor şampuan 300 ml/ }).getByText('2 adet'),
  ).toBeVisible();

  await page.getByRole('button', { name: 'Ürün sat' }).click();
  const sell = page.getByRole('dialog', { name: 'Ürün sat' });
  await sell.getByLabel('Ürün adı veya barkodla ekle').fill('8690000000110');
  await expect(sell.getByRole('button', { name: /^Onarıcı şampuan 250 ml/ })).toBeVisible();
  await sell.getByLabel('Ürün adı veya barkodla ekle').press('Enter');
  await sell.getByRole('button', { name: '420 ₺ al ve satışı kaydet' }).click();
  await expect(sell).toBeHidden();
  await expect(
    table.getByRole('row', { name: /Onarıcı şampuan 250 ml/ }).getByText('14 adet'),
  ).toBeVisible();
});

test("Kasa'da ürün satırından iade, stoka geri (KK9)", async ({ page }) => {
  await cashDemo(page, { products: true });
  await productRoutes(page);
  await page.goto('/kasa');
  await page
    .getByRole('table', { name: 'Günün tahsilatları' })
    .getByText('Ürün satışı · El kremi 75 ml ×2')
    .click();
  const dialog = page.getByRole('dialog', { name: 'Ürün iadesi' });
  await expect(dialog.getByText(/24 → 26 adet/)).toBeVisible();
  await dialog.getByRole('button', { name: 'El kremi 75 ml iade adedini azalt' }).click();
  await expect(dialog.getByText(/24 → 25 adet/)).toBeVisible();
  await dialog.getByLabel('İade nedeni').fill('Ambalajı açılmadan geri getirildi');
  await dialog.getByRole('button', { name: /iadeyi kaydet$/ }).click();
  await expect(dialog).toBeHidden();
});

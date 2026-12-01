import { expect, test } from '@playwright/test';
import type { Locator } from '@playwright/test';

// Tasarım eşitlemesi (docs/tasarim-esitleme/rezervasyon-ve-tanitim.md, tanıtım): MainMobil #3, Fiyatlar #4,
// FiyatlarMobil #2. Görsel karar ekran görüntüsüyle gözle karşılaştırılır; burada geri dönmesin diye düzeni denetler.

const lineHeight = async (locator: Locator) =>
  locator.evaluate((el) => parseFloat(getComputedStyle(el).lineHeight));

test('MainMobil: deneme şeridindeki iki düğme 390 px’te yan yana', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/');
  const cta = page.getByRole('heading', { level: 2, name: /deneyin$/ }).locator('xpath=../..');
  const trial = await cta.getByRole('link', { name: 'Ücretsiz dene' }).boundingBox();
  const prices = await cta.getByRole('link', { name: 'Fiyatları gör' }).boundingBox();
  expect(trial && prices).toBeTruthy();
  if (!trial || !prices) return;
  expect(Math.abs(trial.y - prices.y)).toBeLessThan(1);
  expect(prices.x).toBeGreaterThanOrEqual(trial.x + trial.width);
});

test('Fiyatlar: "Önerilen" rozeti koyu mercan zemin üstünde beyaz yazı', async ({ page }) => {
  for (const theme of ['light', 'dark'] as const) {
    await page.emulateMedia({ colorScheme: theme });
    await page.goto('/fiyatlar/');
    const badge = page.getByText('Önerilen', { exact: true });
    const { color, background } = await badge.evaluate((el) => {
      const style = getComputedStyle(el);
      return { color: style.color, background: style.backgroundColor };
    });
    expect(color, theme).toBe('rgb(255, 255, 255)');
    // mercan-600 (#B54A30): blok-vurgu tokenı
    expect(background, theme).toBe('rgb(181, 74, 48)');
  }
});

test('FiyatlarMobil: kontör satırlarında paket ve fiyat metni tek satır', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/fiyatlar/');
  const rows = page.locator('dl > div');
  expect(await rows.count()).toBeGreaterThan(0);
  for (const row of await rows.all()) {
    for (const cell of [row.locator('dt'), row.locator('dd')]) {
      const box = await cell.boundingBox();
      const line = await lineHeight(cell);
      expect(box, await cell.innerText()).toBeTruthy();
      expect(box?.height ?? Infinity, await cell.innerText()).toBeLessThan(line * 1.5);
    }
  }
});

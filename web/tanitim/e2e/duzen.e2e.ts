import { expect, test } from '@playwright/test';

// Tasarım eşitlemesi (docs/tasarim-esitleme/rezervasyon-ve-tanitim.md, tanıtım): MainMobil #3, Fiyatlar #4,
// FiyatlarMobil #2. Görsel karar ekran görüntüsüyle gözle karşılaştırılır; burada geri dönmesin diye düzeni denetler.

test('MainMobil: deneme şeridindeki iki düğme 390 px’te yan yana', async ({ page }) => {
  await page.emulateMedia({ reducedMotion: 'reduce' });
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

test('FiyatlarMobil: kontör tablosu yatay taşmaz, karşılaştırma plan sekmeli', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto('/fiyatlar/');
  const table = page.getByRole('table', { name: 'Kontör paketleri' });
  const box = await table.boundingBox();
  expect(box?.width ?? Infinity).toBeLessThanOrEqual(390);
  const tabs = page.getByRole('group', { name: 'Karşılaştırılacak plan' });
  await expect(tabs.getByRole('button', { name: 'Salon', exact: true })).toHaveAttribute(
    'aria-pressed',
    'true',
  );
  await tabs.getByRole('button', { name: 'Salon Plus' }).click();
  await expect(page.getByRole('table', { name: 'Salon Plus planı' })).toContainText('Sınırsız');
  expect(await page.evaluate(() => document.documentElement.scrollWidth)).toBeLessThanOrEqual(390);
});

test('Ana sayfa: üç dert kartındaki ekranlar aynı hizadan başlar', async ({ page }) => {
  // Belirme geçişi kartları kademeli kaydırır; düzen hareketsiz ölçülür.
  await page.emulateMedia({ reducedMotion: 'reduce' });
  await page.goto('/');
  const shots = page.locator('#ozellikler li picture');
  await expect(shots).toHaveCount(3);
  const tops = await shots.evaluateAll((els) =>
    els.map((el) => Math.round(el.getBoundingClientRect().top)),
  );
  expect(new Set(tops).size, tops.join(',')).toBe(1);
});

test('Son bölüm ile alt bilgi arasında 96 px boşluk (Main, Fiyatlar)', async ({ page }) => {
  for (const [path, width] of [
    ['/', 1440],
    ['/fiyatlar/', 1440],
    ['/', 390],
  ] as const) {
    await page.setViewportSize({ width, height: 900 });
    await page.goto(path);
    const gap = await page.evaluate(() => {
      const footer = document.querySelector('footer');
      const last = document.querySelector('main')?.lastElementChild;
      if (!footer || !last) return null;
      return Math.round(footer.getBoundingClientRect().top - last.getBoundingClientRect().bottom);
    });
    expect(gap, `${path} ${String(width)}`).toBe(96);
  }
});

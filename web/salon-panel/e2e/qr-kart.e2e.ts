import { readFile } from 'node:fs/promises';
import { expect, test } from '@playwright/test';
import type { Page } from '@playwright/test';
import { firstWeekDemo } from './setup-demo';

// Kural: T-40 (2), T-41 (8); bildirim-dagitim/QrKart (QR masa kartı) ve Hikaye (hikâye görseli). Kart PNG olarak iner, yazdırmaya uygun
// çözünürlüktedir ve temadan bağımsızdır (koyu temada da açık kart). İndirilen kart yan yana karşılaştırma için
// e2e-results/ekranlar/QrKart.png olarak saklanır.

async function downloadCard(
  page: Page,
  theme: 'light' | 'dark',
  label = 'QR kartı indir',
  file = /^[a-z0-9-]+-qr-kart\.png$/,
): Promise<Buffer> {
  await page.emulateMedia({ colorScheme: theme });
  await page.addInitScript((value) => {
    localStorage.setItem('omvila.tema', value);
  }, theme);
  await firstWeekDemo(page, '2026-11-25T09:30:00+03:00');
  await page.goto('/');
  const button = page.getByRole('button', { name: label });
  const [download] = await Promise.all([page.waitForEvent('download'), button.click()]);
  expect(download.suggestedFilename()).toMatch(file);
  return readFile(await download.path());
}

test('QR masa kartı PNG olarak iner; koyu temada da aynı açık kart', async ({ page, browser }) => {
  const light = await downloadCard(page, 'light');
  // PNG imzası ve IHDR boyutu: 420 × 595 birimlik kart 4 kat (1680 × 2380 px).
  expect(light.subarray(1, 4).toString('ascii')).toBe('PNG');
  expect(light.readUInt32BE(16)).toBe(1680);
  expect(light.readUInt32BE(20)).toBe(2380);
  await page.screenshot({ path: 'e2e-results/ekranlar/QrKartIndir.png' });
  const { writeFile } = await import('node:fs/promises');
  await writeFile('e2e-results/ekranlar/QrKart.png', light);

  const darkPage = await browser.newPage({ baseURL: 'http://localhost:5180' });
  const dark = await downloadCard(darkPage, 'dark');
  await darkPage.close();
  expect(dark.equals(light)).toBe(true);
});

// Kural: T-40 (2), bildirim-dagitim/Hikaye: hikâye boyutunda (1080 × 1920) PNG, temadan bağımsız.
test('hikâye görseli PNG olarak iner; koyu temada da aynı', async ({ page, browser }) => {
  const label = 'Hikâye görselini indir';
  const file = /^[a-z0-9-]+-hikaye\.png$/;
  const light = await downloadCard(page, 'light', label, file);
  expect(light.readUInt32BE(16)).toBe(1080);
  expect(light.readUInt32BE(20)).toBe(1920);
  const { writeFile } = await import('node:fs/promises');
  await writeFile('e2e-results/ekranlar/Hikaye.png', light);

  const darkPage = await browser.newPage({ baseURL: 'http://localhost:5180' });
  const dark = await downloadCard(darkPage, 'dark', label, file);
  await darkPage.close();
  expect(dark.equals(light)).toBe(true);
});

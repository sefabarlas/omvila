import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { expect, test } from '@playwright/test';
import type { Page } from '@playwright/test';
import { firstWeekDemo } from './setup-demo';

// Kural: T-40; bildirim-dagitim/Hikaye (Hikâye görseli), GenelBakisBos (ikinci buton). Görsel 1080 × 1920 PNG olarak
// iner ve temadan bağımsızdır (koyu temada da aynı açık görsel). İndirilen görsel yan yana karşılaştırma için
// e2e-results/ekranlar/Hikaye.png olarak saklanır.

async function downloadStory(page: Page, theme: 'light' | 'dark'): Promise<Buffer> {
  await page.emulateMedia({ colorScheme: theme });
  await page.addInitScript((value) => {
    localStorage.setItem('omvila.tema', value);
  }, theme);
  await firstWeekDemo(page, '2026-11-25T09:30:00+03:00');
  await page.goto('/');
  const button = page.getByRole('button', { name: 'Hikâye görseli indir' });
  const [download] = await Promise.all([page.waitForEvent('download'), button.click()]);
  expect(download.suggestedFilename()).toMatch(/^[a-z0-9-]+-hikaye\.png$/);
  return readFile(await download.path());
}

test('Hikâye görseli PNG olarak iner; koyu temada da aynı açık görsel', async ({
  page,
  browser,
}) => {
  const light = await downloadStory(page, 'light');
  expect(light.subarray(1, 4).toString('ascii')).toBe('PNG');
  expect(light.readUInt32BE(16)).toBe(1080);
  expect(light.readUInt32BE(20)).toBe(1920);
  await mkdir('e2e-results/ekranlar', { recursive: true });
  await writeFile('e2e-results/ekranlar/Hikaye.png', light);

  const darkPage = await browser.newPage({ baseURL: 'http://localhost:5180' });
  const dark = await downloadStory(darkPage, 'dark');
  await darkPage.close();
  expect(dark.equals(light)).toBe(true);
});

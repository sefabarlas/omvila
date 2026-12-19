// Kaydırmalı gönderiyi PNG yapar (Instagram 4:5, 1080×1350).
// Kullanım: node docs/pazarlama/reels/ortak/sayfala.mjs <klasör>
// <klasör>/sayfalar.html içindeki her <section class="sayfa">, sırasıyla <klasör>/01.png, 02.png… olarak yazılır.
import { createRequire } from 'node:module';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const reels = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(resolve(reels, '../../../web/tanitim/package.json'));
const { chromium } = require('@playwright/test');

const ad = process.argv[2];
if (!ad) {
  console.error('Kullanım: node docs/pazarlama/reels/ortak/sayfala.mjs <klasör>');
  process.exit(1);
}
const klasor = join(reels, ad);
const browser = await chromium.launch({ channel: 'chrome' });
const page = await browser.newPage({ viewport: { width: 1080, height: 1350 }, deviceScaleFactor: 1 });
await page.goto(`file://${join(klasor, 'sayfalar.html')}`);
await page.evaluate(() => document.fonts.ready);
await page.waitForLoadState('networkidle');
const sayfalar = page.locator('section.sayfa');
const n = await sayfalar.count();
for (let i = 0; i < n; i++) {
  const yol = join(klasor, `${String(i + 1).padStart(2, '0')}.png`);
  await sayfalar.nth(i).screenshot({ path: yol });
  console.log(yol);
}
await browser.close();

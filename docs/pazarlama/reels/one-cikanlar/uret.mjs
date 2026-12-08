// Öne çıkan hikâye kapaklarını ve kartlarını PNG yapar: node docs/pazarlama/reels/one-cikanlar/uret.mjs
// kapaklar.html ve hikayeler.html'deki id'li her <section>, <id>.png olarak bu klasöre yazılır.
import { createRequire } from 'node:module';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const burasi = dirname(fileURLToPath(import.meta.url));
const require = createRequire(resolve(burasi, '../../../../web/tanitim/package.json'));
const { chromium } = require('@playwright/test');

const browser = await chromium.launch({ channel: 'chrome' });
const page = await browser.newPage({ viewport: { width: 1080, height: 1920 }, deviceScaleFactor: 1 });
for (const dosya of ['kapaklar.html', 'hikayeler.html']) {
  await page.goto(`file://${join(burasi, dosya)}`);
  await page.evaluate(() => document.fonts.ready);
  await page.waitForLoadState('networkidle');
  for (const id of await page.$$eval('section[id]', (s) => s.map((e) => e.id))) {
    await page.locator(`#${id}`).screenshot({ path: join(burasi, `${id}.png`) });
    console.log(`${id}.png`);
  }
}
await browser.close();

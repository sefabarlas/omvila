// Bağlantı önizleme görseli (Open Graph, 1200×630) → public/ekranlar/paylasim.png. Metin, logo ve ekran görüntüsü ana
// sayfanın açılışıyla aynı; renk ve yazı marka tokenlarından. Bunlar değişince yeniden çalıştırılıp commit edilir.
import { rm, writeFile } from 'node:fs/promises';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { chromium } from '@playwright/test';

const root = new URL('../', import.meta.url);
const file = (path) => new URL(path, root).href;
const tokens = '../../packages/design-tokens/';

const html = `<!DOCTYPE html><html lang="tr"><meta charset="utf-8">
<link rel="stylesheet" href="${file(`${tokens}dist/fonts.css`)}">
<link rel="stylesheet" href="${file(`${tokens}dist/marka.css`)}">
<style>
  * { box-sizing: border-box; margin: 0; }
  body { width: 1200px; height: 630px; overflow: hidden; position: relative; background: var(--zemin-marka);
    color: var(--metin-ters); font-family: var(--yazi-aile-sans); }
  .text { position: absolute; left: 72px; top: 64px; bottom: 64px; width: 470px; display: flex;
    flex-direction: column; justify-content: space-between; }
  .logo { height: 60px; align-self: flex-start; }
  h1 { font-size: 76px; line-height: 80px; font-weight: 700; letter-spacing: -0.02em; }
  p { font-size: 28px; line-height: 38px; }
  /* Yalnız takvim: kenar menüsü ve demo hesabının uyarı şeritleri kadraj dışında kalır. */
  .shot { position: absolute; left: 600px; top: 84px; width: 640px; height: 600px; overflow: hidden;
    border-radius: var(--kose-xl); box-shadow: var(--golge-lg); }
  .shot img { position: absolute; width: 1120px; left: -200px; top: -170px; }
</style>
<div class="text">
  <img class="logo" src="${file(`${tokens}assets/logos/omvila-logo-yatay-ters.svg`)}">
  <h1>Saatiniz boş kalmasın</h1>
  <p>Randevuyla çalışan işletmeler için online randevu</p>
</div>
<div class="shot"><img src="${file('public/ekranlar/salon-takvim.webp')}"></div>
</html>`;

const temporary = fileURLToPath(new URL('paylasim-gorseli.tmp.html', root));
const browser = await chromium.launch(process.env.CI ? {} : { channel: 'chrome' });
try {
  await writeFile(temporary, html);
  const page = await browser.newPage({ viewport: { width: 1200, height: 630 } });
  await page.goto(pathToFileURL(temporary).href);
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({
    path: fileURLToPath(new URL('public/ekranlar/paylasim.png', root)),
  });
} finally {
  await browser.close();
  await rm(temporary, { force: true });
}

// Bir reels klasörünü MP4 yapar (1080×1920, 30 fps).
// Kullanım: node docs/pazarlama/reels/ortak/kaydet.mjs <klasör> <süre_sn>
//
// <klasör>/video.html     sahneler; animasyonlar CSS'tedir, her kare document.getAnimations() ile sarılıp görüntülenir
// <klasör>/ses.mp3        seslendirme; varsa eklenir, <meta name="ses-gecikme" content="<ms>"> ile geciktirilir (varsayılan 0)
// <klasör>/efekt.wav      efekt.py'nin ürettiği efektler; gecikmesiz eklenir, seslendirme varsa altında kısık kalır
// <klasör>/<klasör>.mp4   çıktı
// <klasör>/kapak.png      <meta name="kapak" content="<sn>"> varsa o kare (Instagram kapağı)
import { createRequire } from 'node:module';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdtempSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const reels = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const require = createRequire(resolve(reels, '../../../web/tanitim/package.json'));
const { chromium } = require('@playwright/test');

const ad = process.argv[2];
const sure = Number(process.argv[3]);
if (!ad || !Number.isFinite(sure)) {
  console.error('Kullanım: node docs/pazarlama/reels/ortak/kaydet.mjs <klasör> <süre_sn>');
  process.exit(1);
}
const klasor = join(reels, ad);
const fps = 30;
const kareler = mkdtempSync(join(tmpdir(), `reels-${ad}-`));

const seek = (page, ms) =>
  page.evaluate((t) => {
    for (const a of document.getAnimations()) {
      a.pause();
      a.currentTime = t;
    }
  }, ms);

const browser = await chromium.launch({ channel: 'chrome' });
const page = await browser.newPage({ viewport: { width: 1080, height: 1920 }, deviceScaleFactor: 1 });
// Animasyonlar yüklenirken hiç oynamasın: oynayıp duraklatılan bir animasyonun eski hâli, kendi gecikmesi
// dolana kadar ekranda kalabiliyor (Chrome; ilk karelerde yarım çizilmiş öğe). Kareler aşağıda tek tek sarılır.
await page.addInitScript(() => {
  const ekle = () => {
    const stil = document.createElement('style');
    stil.textContent = '*, *::before, *::after { animation-play-state: paused !important; }';
    document.documentElement.appendChild(stil);
  };
  if (document.documentElement) ekle();
  else new MutationObserver((_, g) => { if (document.documentElement) { g.disconnect(); ekle(); } }).observe(document, { childList: true });
});
await page.goto(`file://${join(klasor, 'video.html')}`);
await page.evaluate(() => document.fonts.ready);
await page.waitForLoadState('networkidle');
const meta = (name) =>
  page.evaluate((n) => Number(document.querySelector(`meta[name="${n}"]`)?.getAttribute('content') ?? NaN), name);
const kapakSn = await meta('kapak');
const gecikme = (await meta('ses-gecikme')) || 0;

const toplam = Math.round(sure * fps);
// Yükleme sırasında animasyonlar gerçek zamanda ilerler; ilk kare bu kaymayı taşımasın diye başa sarılıp iki kare beklenir.
await seek(page, 0);
await page.evaluate(() => new Promise((r) => requestAnimationFrame(() => requestAnimationFrame(r))));
for (let i = 0; i < toplam; i++) {
  await seek(page, (i * 1000) / fps);
  await page.screenshot({ path: join(kareler, `${String(i).padStart(4, '0')}.png`) });
}
if (Number.isFinite(kapakSn)) {
  await seek(page, kapakSn * 1000);
  await page.screenshot({ path: join(klasor, 'kapak.png') });
}
await browser.close();

const ses = join(klasor, 'ses.mp3');
const efekt = join(klasor, 'efekt.wav');
const girdiler = [];
const izler = [];
if (existsSync(ses)) {
  girdiler.push('-i', ses);
  izler.push(`[${girdiler.length / 2}:a]adelay=${gecikme}:all=1[s]`);
}
if (existsSync(efekt)) {
  girdiler.push('-i', efekt);
  izler.push(`[${girdiler.length / 2}:a]volume=${existsSync(ses) ? 0.35 : 1}[e]`);
}
const etiketler = izler.map((iz) => iz.slice(iz.lastIndexOf('[')));
const karisim = etiketler.length > 1
  ? `${izler.join(';')};${etiketler.join('')}amix=inputs=2:duration=longest:normalize=0,alimiter=limit=0.89:level=disabled,apad[a]`
  : `${izler.join(';')};${etiketler[0] ?? ''}apad[a]`;
const sesArg = izler.length
  ? [...girdiler, '-filter_complex', karisim, '-map', '0:v', '-map', '[a]', '-c:a', 'aac', '-b:a', '192k', '-shortest']
  : [];
const cikti = join(klasor, `${ad}.mp4`);
execFileSync('ffmpeg', ['-y', '-loglevel', 'error', '-framerate', String(fps), '-i', join(kareler, '%04d.png'), ...sesArg,
  '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '18', '-preset', 'slow', '-movflags', '+faststart', cikti]);
rmSync(kareler, { recursive: true, force: true });
console.log(`${cikti} (${toplam} kare${existsSync(ses) ? ', seslendirme' : ''}${existsSync(efekt) ? ', efekt' : ''})`);

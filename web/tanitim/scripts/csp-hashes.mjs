// Statik çıktının satır içi betiklerine CSP özeti (A3 bulgu 19; docs/mimari/test-ortami.md § Güvenlik başlıkları).
// `next build` sonrası out/ altındaki her HTML'e, o sayfanın satır içi <script> içeriklerinin sha256 özetlerini taşıyan
// bir <meta http-equiv="Content-Security-Policy"> eklenir. Kenar Caddy'nin politikası satır içine izin verir; tarayıcı
// iki politikayı kesiştirdiği için yalnız derlemede özeti alınmış betik çalışır, araya sokulan betik engellenir.
import { createHash } from 'node:crypto';
import { readdir, readFile, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';

const inlineScript = /<script\b([^>]*)>([\s\S]*?)<\/script>/gi;
const marker = 'http-equiv="Content-Security-Policy"';

/** Sayfadaki satır içi betiklerin (src'siz) CSP özet kaynakları, ilk görülme sırasıyla ve tekrarsız. */
export function inlineScriptHashes(html) {
  const hashes = new Set();
  for (const [, attributes, body] of html.matchAll(inlineScript)) {
    if (/\bsrc\s*=/i.test(attributes)) {
      continue;
    }

    hashes.add(`'sha256-${createHash('sha256').update(body, 'utf8').digest('base64')}'`);
  }

  return [...hashes];
}

/** Sayfaya özetli CSP meta etiketini ekler (<head>'in başına, charset'ten sonra). Etiket zaten varsa hata. */
export function withCspMeta(html) {
  if (html.includes(marker)) {
    throw new Error('Sayfada zaten CSP meta etiketi var');
  }

  const policy = ["script-src 'self'", ...inlineScriptHashes(html)].join(' ');
  const meta = `<meta ${marker} content="${policy}; object-src 'none'; base-uri 'self'"/>`;
  const charset = /<meta charSet="utf-8"\/>/i;
  if (charset.test(html)) {
    return html.replace(charset, (tag) => tag + meta);
  }

  if (!/<head>/i.test(html)) {
    throw new Error('Sayfada <head> yok');
  }

  return html.replace(/<head>/i, (tag) => tag + meta);
}

async function htmlFiles(directory) {
  const entries = await readdir(directory, { withFileTypes: true, recursive: true });
  return entries
    .filter((e) => e.isFile() && e.name.endsWith('.html'))
    .map((e) => join(e.parentPath, e.name));
}

async function main() {
  const out = fileURLToPath(new URL('../out', import.meta.url));
  const files = await htmlFiles(out);
  for (const file of files) {
    await writeFile(file, withCspMeta(await readFile(file, 'utf8')));
  }

  console.log(`CSP özetleri ${files.length} sayfaya yazıldı.`);
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  await main();
}

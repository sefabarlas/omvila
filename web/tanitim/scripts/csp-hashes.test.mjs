// Kural: A3 bulgu 19 (test-ortami.md § Güvenlik başlıkları): statik sayfanın satır içi betikleri yalnız derleme anı
// özetleriyle çalışır; her sayfa kendi özetlerini taşır.
import { createHash } from 'node:crypto';
import { describe, expect, it } from 'vitest';
import { inlineScriptHashes, withCspMeta } from './csp-hashes.mjs';

const sha = (text) => `'sha256-${createHash('sha256').update(text, 'utf8').digest('base64')}'`;
const page =
  '<!DOCTYPE html><html lang="tr"><head><meta charSet="utf-8"/><script>document.documentElement.dataset.theme="dark"</script>' +
  '<script src="/_next/static/chunks/a.js" async=""></script></head><body>' +
  '<script>self.__next_f.push([1,"ş"])</script><script id="_R_">x()</script><script>x()</script></body></html>';

describe('csp-hashes', () => {
  it('yalnız satır içi betiklerin özetini, tekrarsız verir', () => {
    expect(inlineScriptHashes(page)).toEqual([
      sha('document.documentElement.dataset.theme="dark"'),
      sha('self.__next_f.push([1,"ş"])'),
      sha('x()'),
    ]);
  });

  it('meta etiketini charset’ten hemen sonra, betiklerden önce ekler', () => {
    const html = withCspMeta(page);

    const meta = html.indexOf('http-equiv="Content-Security-Policy"');
    expect(meta).toBeGreaterThan(html.indexOf('<meta charSet="utf-8"/>'));
    expect(meta).toBeLessThan(html.indexOf('<script'));
    expect(html).toContain(
      `content="script-src 'self' ${inlineScriptHashes(page).join(' ')}; object-src 'none'; base-uri 'self'"`,
    );
    expect(html).not.toContain('unsafe-inline');
  });

  it('iki kez çalıştırılamaz', () => {
    expect(() => withCspMeta(withCspMeta(page))).toThrow();
  });
});

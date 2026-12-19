// Kural: A3 bulgu 19 (test-ortami.md § Güvenlik başlıkları): rezervasyon sayfasında satır içi betik yalnız istek başına
// nonce ile çalışır; 'unsafe-inline' yok, 'unsafe-eval' yalnız geliştirmede.
import { describe, expect, it } from 'vitest';
import { NextRequest } from 'next/server';
import { proxy } from '@/proxy';
import { createNonce, nonceHeader, scriptPolicy } from './csp';

describe('csp', () => {
  it('her çağrıda farklı, 128 bit base64 nonce üretir', () => {
    const a = createNonce();
    expect(a).toMatch(/^[A-Za-z0-9+/]{22}==$/);
    expect(createNonce()).not.toBe(a);
  });

  it('betik politikası nonce ve strict-dynamic taşır, unsafe-inline taşımaz', () => {
    expect(scriptPolicy('abc', false)).toBe(
      "script-src 'nonce-abc' 'strict-dynamic'; object-src 'none'; base-uri 'self'",
    );
    expect(scriptPolicy('abc', true)).toContain("'unsafe-eval'");
    expect(scriptPolicy('abc', false)).not.toContain('unsafe');
  });

  it('proxy aynı nonce’u istek başlığına ve yanıt politikasına yazar', () => {
    const response = proxy(new NextRequest('https://www.test.omvila.com.tr/kuafor-defne'));

    const policy = response.headers.get('content-security-policy') ?? '';
    const forwarded = response.headers.get(`x-middleware-request-${nonceHeader}`);
    expect(forwarded).toBeTruthy();
    expect(policy).toContain(`'nonce-${forwarded ?? ''}'`);
    expect(response.headers.get('x-middleware-request-content-security-policy')).toBe(policy);
    expect(
      proxy(new NextRequest('https://www.test.omvila.com.tr/kuafor-defne')).headers.get(
        'content-security-policy',
      ),
    ).not.toBe(policy);
  });
});

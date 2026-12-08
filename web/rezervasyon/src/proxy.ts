import { NextResponse, type NextRequest } from 'next/server';
import { createNonce, nonceHeader, scriptPolicy } from '@/lib/csp';

// Her sayfa isteğine yeni nonce (lib/csp.ts). Politika hem isteğe (Next nonce'u buradan okur) hem yanıta yazılır.
export function proxy(request: NextRequest) {
  const nonce = createNonce();
  const policy = scriptPolicy(nonce, process.env.NODE_ENV === 'development');
  const headers = new Headers(request.headers);
  headers.set(nonceHeader, nonce);
  headers.set('Content-Security-Policy', policy);
  const response = NextResponse.next({ request: { headers } });
  response.headers.set('Content-Security-Policy', policy);
  return response;
}

// Statik varlıklar, görsel iyileştirme ve önceden getirme (next/link) betik çalıştırmaz; politika gerekmez.
export const config = {
  matcher: [
    {
      source: '/((?!_next/static|_next/image|favicon.ico|icon.svg|\\.well-known).*)',
      missing: [
        { type: 'header', key: 'next-router-prefetch' },
        { type: 'header', key: 'purpose', value: 'prefetch' },
      ],
    },
  ],
};

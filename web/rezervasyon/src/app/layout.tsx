import '@omvila/design-tokens/fonts.css';
import '@omvila/design-tokens/mobil.css';
import './global.css';
import type { Metadata, Viewport } from 'next';
import { headers } from 'next/headers';
import type { ReactNode } from 'react';
import { ThemeSync } from '@/components/ThemeSync';
import { nonceHeader } from '@/lib/csp';
import { siteUrl } from '@/lib/metadata';

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl),
  title: 'OMVILA',
  applicationName: 'OMVILA',
};

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  colorScheme: 'light dark',
};

// Koyu tema tokenları [data-theme='dark'] ile açılır (design-tokens). Sayfa sistem temasını izler; ilk boyamadan
// önce çalışsın diye <head>'de eşzamanlı satır içi betik (dosya isteği yok, titreme yok). Metin sabit,
// kullanıcı verisi içermez; React metin kaçışı betiği bozmasın diye < > & ' kullanılmaz.
// Hidrasyondan sonrasını ThemeSync üstlenir. Betik istek başına nonce'u taşır (proxy.ts, lib/csp.ts).
const themeScript =
  'document.documentElement.dataset.theme=' +
  'matchMedia("(prefers-color-scheme: dark)").matches?"dark":"light"';

export default async function RootLayout({ children }: { children: ReactNode }) {
  const nonce = (await headers()).get(nonceHeader) ?? undefined;
  return (
    <html lang="tr" suppressHydrationWarning>
      <head>
        <script nonce={nonce}>{themeScript}</script>
      </head>
      <body>
        <ThemeSync />
        {children}
      </body>
    </html>
  );
}

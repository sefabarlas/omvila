import '@omvila/design-tokens/fonts.css';
import '@omvila/design-tokens/mobil.css';
import './global.css';
import type { Metadata, Viewport } from 'next';
import { headers } from 'next/headers';
import type { ReactNode } from 'react';
import { ThemeSync } from '@/components/ThemeSync';
import { runtimeConfigScript } from '@omvila/ui-web/runtime-config';
import { nonceHeader } from '@/lib/csp';
import { browserConfig, siteUrl } from '@/lib/runtime-config';

// Kök adres istekte okunur (SITE_URL çalışma zamanı ayarı; ADR-0013).
export function generateMetadata(): Metadata {
  return {
    metadataBase: new URL(siteUrl()),
    title: 'OMVILA',
    applicationName: 'OMVILA',
  };
}

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  colorScheme: 'light dark',
};

// Koyu tema tokenları [data-theme='dark'] ile açılır (design-tokens). Sayfa sistem temasını izler; ilk boyamadan
// önce çalışsın diye <head>'de eşzamanlı satır içi betik (dosya isteği yok, titreme yok). Metin sabit,
// kullanıcı verisi içermez; React metin kaçışı betiği bozmasın diye < > & ' kullanılmaz.
// Hidrasyondan sonrasını ThemeSync üstlenir. Betik istek başına nonce'u taşır (proxy.ts, lib/csp.ts).
// Çalışma zamanı ayarı da (API kökü; ADR-0013) aynı yolla, uygulama betiklerinden önce: kapsayıcı ortamından gelir,
// imaj her ortamda aynıdır.
const themeScript =
  'document.documentElement.dataset.theme=' +
  'matchMedia("(prefers-color-scheme: dark)").matches?"dark":"light"';

export default async function RootLayout({ children }: { children: ReactNode }) {
  const nonce = (await headers()).get(nonceHeader) ?? undefined;
  return (
    <html lang="tr" suppressHydrationWarning>
      <head>
        <script nonce={nonce}>{themeScript}</script>
        <script nonce={nonce}>{runtimeConfigScript(browserConfig())}</script>
      </head>
      <body>
        <ThemeSync />
        {children}
      </body>
    </html>
  );
}

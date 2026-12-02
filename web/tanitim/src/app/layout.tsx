import '@omvila/design-tokens/fonts.css';
import '@omvila/design-tokens/marka.css';
import './global.css';
import type { Metadata, Viewport } from 'next';
import type { ReactNode } from 'react';
import { preload } from 'react-dom';
import { SiteFooter } from '@/components/SiteFooter';
import { Motion } from '@/components/Motion';
import { SiteHeader } from '@/components/SiteHeader';
import { ThemeSync } from '@/components/ThemeSync';
import { siteUrl } from '@/lib/site';

// Yazı tipi ilk boyamadan önce gelsin: geç gelen yazı tipi (font-display: swap) satırları kaydırır (CLS).
// fonts.css'in çıkardığı dosyayla aynı adres; ikinci indirme olmaz.
const fontUrls = [
  new URL('@omvila/design-tokens/fonts/PlusJakartaSans-Latin-Variable.woff2', import.meta.url).href,
  new URL('@omvila/design-tokens/fonts/PlusJakartaSans-LatinExt-Variable.woff2', import.meta.url)
    .href,
];

export const metadata: Metadata = {
  metadataBase: new URL(siteUrl()),
  title: 'OMVILA',
  applicationName: 'OMVILA',
};

export const viewport: Viewport = {
  width: 'device-width',
  initialScale: 1,
  colorScheme: 'light dark',
};

// Koyu tema tokenları [data-theme='dark'] ile açılır (design-tokens). Kayıtlı tercih (Açık/Koyu; tema menüsü) yoksa
// sistem teması izlenir; ilk boyamadan önce çalışsın diye <head>'de eşzamanlı satır içi betik. Hidrasyondan sonrasını
// ThemeSync üstlenir.
const themeScript =
  'try{var p=localStorage.getItem("omvila.tema")}catch(e){}' +
  'document.documentElement.dataset.theme=p==="dark"||(p!=="light"&&' +
  'matchMedia("(prefers-color-scheme: dark)").matches)?"dark":"light"';

export default function RootLayout({ children }: { children: ReactNode }) {
  for (const href of fontUrls) preload(href, { as: 'font', type: 'font/woff2', crossOrigin: '' });
  return (
    <html lang="tr" data-scroll-behavior="smooth" suppressHydrationWarning>
      <head>
        <script>{themeScript}</script>
      </head>
      <body>
        <ThemeSync />
        <Motion />
        <SiteHeader />
        <main>{children}</main>
        <SiteFooter />
      </body>
    </html>
  );
}

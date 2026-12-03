import type { Metadata } from 'next';
import Link from 'next/link';
import ui from '@/components/ui.module.css';
import { SiteFooter } from '@/components/SiteFooter';
import { SiteHeader } from '@/components/SiteHeader';
import styles from './(site)/yasal/[slug]/page.module.css';
import { cx } from '@/lib/cx';

export const metadata: Metadata = {
  title: 'Sayfa bulunamadı · OMVILA',
  robots: { index: false, follow: false },
};

export default function NotFound() {
  // Kök düzende çizilir (route grubu dışında); üst menü ve alt bilgi burada eklenir.
  return (
    <>
      <SiteHeader />
      <main>
        <section className={cx(ui.container, styles.page)}>
          <h1 className={ui.sectionTitle}>Sayfa bulunamadı</h1>
          <p className={ui.lead}>Adres yanlış yazılmış ya da sayfa kaldırılmış olabilir.</p>
          <p>
            <Link href="/" className={cx(ui.button, ui.primary)}>
              Ana sayfaya dön
            </Link>
          </p>
        </section>
      </main>
      <SiteFooter />
    </>
  );
}

import { Bell, CalendarCheck, Landmark } from 'lucide-react';
import Link from 'next/link';
import type { CSSProperties, ReactNode } from 'react';
import { Logo } from '@/components/Logo';
import { Screenshot } from '@/components/Screenshot';
import { ThemeMenu, ThemeSwitch } from '@/components/ThemeMenu';
import ui from '@/components/ui.module.css';
import { cx } from '@/lib/cx';
import { pageMetadata } from '@/lib/metadata';
import { site } from '@/lib/site';
import { LaunchForm } from './LaunchForm';
import styles from './page.module.css';

// Açılışa kadar omvila.com.tr bu sayfayı gösterir (T-153 (1)); site haritasında yoktur.
export const metadata = pageMetadata({
  title: 'OMVILA · Yakında yayında',
  description:
    'OMVILA, randevuyla çalışan işletmeler için online randevu ve işletme yönetimi. Açıldığında size haber verelim.',
  path: '/yakinda/',
});

/** Açılış girişi (global.css [data-enter]); `slide` başlığı ilk boyamada görünür tutar (LCP). */
function enter(
  step: number,
  slide = false,
): { 'data-enter': true | 'slide'; style: CSSProperties } {
  return { 'data-enter': slide ? 'slide' : true, style: { '--enter-step': step } as CSSProperties };
}

const points: { icon: ReactNode; text: string }[] = [
  {
    icon: <CalendarCheck size={22} aria-hidden />,
    text: 'Müşterileriniz bağlantınızdan uygulama indirmeden randevu alır.',
  },
  {
    icon: <Bell size={22} aria-hidden />,
    text: 'Hatırlatma kendiliğinden gider; gelmeyen müşteriden kapora istenir.',
  },
  {
    icon: <Landmark size={22} aria-hidden />,
    text: 'Kapora doğrudan sizin hesabınıza geçer, OMVILA komisyon almaz.',
  },
];

/** Yakinda.png: menüsüz üst bar, durum etiketi, "Haber al" formu, ürün görselleri, sade alt bilgi. */
export default function ComingSoonPage() {
  return (
    <div className={styles.page}>
      <header className={cx(ui.container, styles.header)}>
        <Link href="/yakinda/" aria-label="OMVILA">
          <Logo />
        </Link>
        <ThemeMenu alwaysVisible />
      </header>
      <main className={styles.main}>
        <section className={cx(ui.container, styles.hero)}>
          <div className={styles.text}>
            <p className={styles.status} {...enter(0)}>
              <span className={styles.dot} aria-hidden />
              Yakında yayında
            </p>
            <h1 className={styles.title} {...enter(1, true)}>
              Saatiniz boş kalmasın
            </h1>
            <p className={cx(ui.lead, styles.lead)} {...enter(2, true)}>
              OMVILA, randevuyla çalışan işletmeler için online randevu ve işletme yönetimi. Son
              hazırlıkları yapıyoruz; açıldığında size haber verelim.
            </p>
            <div {...enter(3)}>
              <LaunchForm />
              <p className={styles.note}>
                Adresiniz yalnız açılış duyurusu için kullanılır. Verilerinizi nasıl işlediğimizi{' '}
                <Link href="/yasal/kvkk/">KVKK aydınlatma metninde</Link> anlatıyoruz.
              </p>
            </div>
            <ul className={styles.points} {...enter(4)}>
              {points.map((point) => (
                <li key={point.text}>
                  {point.icon}
                  <span>{point.text}</span>
                </li>
              ))}
            </ul>
          </div>
          <div className={styles.visual}>
            <div {...enter(2)}>
              <Screenshot kind="panel" alt="Salon panelinde günlük takvim" />
            </div>
            <div className={styles.phone} {...enter(5)}>
              <Screenshot kind="phone" alt="Müşterinin rezervasyon sayfasında saat seçtiği ekran" />
            </div>
          </div>
        </section>
      </main>
      <footer className={ui.container}>
        <div className={styles.footer}>
          <p className={styles.copyright}>© {site.copyrightYear} OMVILA · Her randevu tek yerde.</p>
          <ThemeSwitch plain />
        </div>
      </footer>
    </div>
  );
}

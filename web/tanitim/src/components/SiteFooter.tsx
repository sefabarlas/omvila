import Link from 'next/link';
import { businessTypeList } from '@/lib/business-types';
import { signInUrl, site } from '@/lib/site';
import { legalPages } from './legal';
import { Logo } from './Logo';
import styles from './SiteFooter.module.css';
import { ThemeSwitch } from './ThemeMenu';
import ui from './ui.module.css';
import { cx } from '@/lib/cx';

export function SiteFooter() {
  return (
    <footer className={styles.footer}>
      <div className={cx(ui.container, styles.grid)}>
        <div className={styles.about}>
          <Logo inverse />
          <p className={styles.muted}>
            Her randevu tek yerde. Randevuyla çalışan her işletme için online randevu ve işletme
            yönetimi.
          </p>
        </div>
        <nav aria-labelledby="footer-urun" className={styles.column}>
          <h2 id="footer-urun" className={styles.heading}>
            Ürün
          </h2>
          <Link href="/#ozellikler">Özellikler</Link>
          <Link href="/kapora/">Kapora</Link>
          <Link href="/fiyatlar/">Fiyatlar</Link>
          <Link href="/rehber/">Rehber</Link>
          <a href={signInUrl()}>Giriş yap</a>
        </nav>
        <nav aria-labelledby="footer-isletme-turleri" className={styles.column}>
          <h2 id="footer-isletme-turleri" className={styles.heading}>
            İşletme türleri
          </h2>
          <div className={styles.types}>
            {businessTypeList.map((type) => (
              <Link key={type.slug} href={`/${type.slug}/`}>
                {type.name}
              </Link>
            ))}
          </div>
        </nav>
        <nav aria-labelledby="footer-yasal" className={styles.column}>
          <h2 id="footer-yasal" className={styles.heading}>
            Yasal
          </h2>
          {legalPages.map((page) => (
            <Link key={page.slug} href={`/yasal/${page.slug}/`}>
              {page.title}
            </Link>
          ))}
        </nav>
      </div>
      <div className={cx(ui.container, styles.bottom)}>
        <p className={styles.copyright}>© {site.copyrightYear} OMVILA</p>
        <ThemeSwitch />
      </div>
    </footer>
  );
}

import type { ReactNode } from 'react';
import styles from './LinkButton.module.css';

interface LinkButtonProps {
  href: string;
  /** Metnin önündeki dekoratif ikon. */
  icon?: ReactNode;
  children: ReactNode;
  /** Tam genişlik (Randevum "Yol tarifi", "İşletmeyi ara"). */
  block?: boolean;
  /** secondary: gri dolgu (varsayılan); ghost: marka renginde metin, zeminsiz (Aydinlatma "Rezervasyon sayfasına dön"). */
  variant?: 'secondary' | 'ghost';
}

/** Buton görünümlü bağlantı ("İşletmeyi ara", "İşletme sayfasına dön"). Dokunma alanı 44 px. */
export function LinkButton({
  href,
  icon,
  children,
  block = false,
  variant = 'secondary',
}: LinkButtonProps) {
  return (
    <a
      className={[styles.link, variant === 'ghost' && styles.ghost, block && styles.block]
        .filter(Boolean)
        .join(' ')}
      href={href}
    >
      {icon ? (
        <span className={styles.icon} aria-hidden="true">
          {icon}
        </span>
      ) : null}
      {children}
    </a>
  );
}

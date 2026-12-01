import { AlertTriangle, CheckCircle2, Info, Lock, XCircle } from 'lucide-react';
import type { ReactNode } from 'react';
import { classNames } from './Button';
import styles from './Banner.module.css';

export type BannerTone = 'bilgi' | 'uyari' | 'hata' | 'basari';

/** Tonun varsayılanı yerine ikon: geri alınamaz işlem `uyari` (üçgen), salt okunur `kilit`. */
export type BannerIcon = 'bilgi' | 'uyari' | 'hata' | 'basari' | 'kilit';

export interface BannerProps {
  tone?: BannerTone;
  /** Verilmezse tonun ikonu (bilgi → i, uyari → üçgen, hata → çarpı, basari → onay). */
  icon?: BannerIcon;
  title?: string;
  children?: ReactNode;
  /** Kullanıcının yapması gereken tek eylem ("Belgeleri yükle"). */
  action?: ReactNode;
  className?: string;
}

const icons = {
  bilgi: Info,
  uyari: AlertTriangle,
  hata: XCircle,
  basari: CheckCircle2,
  kilit: Lock,
} as const;

/** Sayfa üstünde kalıcı durum mesajı. Hata şeridi ekran okuyucuya hemen okunur (role=alert). */
export function Banner({ tone = 'bilgi', icon, title, children, action, className }: BannerProps) {
  const Icon = icons[icon ?? tone];
  return (
    <div
      role={tone === 'hata' ? 'alert' : 'status'}
      className={classNames(styles.banner, styles[tone], className)}
    >
      <span className={styles.icon} aria-hidden="true">
        <Icon size={16} />
      </span>
      <div className={styles.text}>
        {title ? <strong className={styles.title}>{title}</strong> : null}
        {children}
      </div>
      {action ? <div className={styles.action}>{action}</div> : null}
    </div>
  );
}

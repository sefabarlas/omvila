import { cx } from '@/lib/cx';
import styles from './Screenshot.module.css';

// Ürün ekran görüntüleri public/ekranlar'da (kaynak: ürün yüzeylerinin tasarım ve Playwright görüntüleri, demo
// verisi; T-117). Site sistem temasını izlediği için koyu sürüm prefers-color-scheme ile seçilir.
// Panel görüntüsü telefonda LCP öğesidir: 680 px'lik hafif kopyası srcset ile seçilir (yavaş 4G bütçesi).
const shots = {
  panel: { file: 'salon-takvim', width: 960, height: 765, small: 680, frame: 'panel' },
  phone: { file: 'rezervasyon-saat', width: 420, height: 909, small: null, frame: 'phone' },
  reminder: { file: 'musteri-randevu', width: 390, height: 844, small: null, frame: 'phone' },
  transfer: { file: 'rezervasyon-havale', width: 390, height: 1000, small: null, frame: 'phone' },
  waitlist: { file: 'rezervasyon-bekleme', width: 390, height: 844, small: null, frame: 'phone' },
  deposit: { file: 'salon-kapora', width: 960, height: 694, small: null, frame: 'panel' },
  account: { file: 'salon-kapora-hesap', width: 516, height: 400, small: null, frame: 'panel' },
  queue: { file: 'salon-kapida-sira', width: 1180, height: 450, small: null, frame: 'panel' },
  import: { file: 'salon-musteri-aktar', width: 960, height: 614, small: null, frame: 'panel' },
} as const;

export type ScreenshotKind = keyof typeof shots;

const panelSizes = '(width < 900px) calc(100vw - 40px), 640px';

function srcSet(base: string, width: number, small: number | null): string | undefined {
  if (small === null) return undefined;
  return `/ekranlar/${base}-${String(small)}.webp ${String(small)}w, /ekranlar/${base}.webp ${String(width)}w`;
}

export function Screenshot({
  kind,
  alt,
  priority = false,
  className,
}: {
  kind: ScreenshotKind;
  alt: string;
  /** Hero görseli (LCP): hemen ve yüksek öncelikle yüklenir; diğerleri tembel. */
  priority?: boolean;
  className?: string | undefined;
}) {
  const shot = shots[kind];
  const dark = `${shot.file}-koyu`;
  const sizes = shot.small === null ? undefined : panelSizes;
  return (
    <picture className={cx(styles.frame, styles[shot.frame], className)}>
      <source
        srcSet={srcSet(dark, shot.width, shot.small) ?? `/ekranlar/${dark}.webp`}
        sizes={sizes}
        media="(prefers-color-scheme: dark)"
      />
      <img
        src={`/ekranlar/${shot.file}.webp`}
        srcSet={srcSet(shot.file, shot.width, shot.small)}
        sizes={sizes}
        alt={alt}
        width={shot.width}
        height={shot.height}
        loading={priority ? 'eager' : 'lazy'}
        fetchPriority={priority ? 'high' : 'auto'}
        decoding="async"
      />
    </picture>
  );
}

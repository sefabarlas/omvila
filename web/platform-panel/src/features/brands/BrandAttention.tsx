import { Banner } from '@omvila/ui-web/panel';
import { attentionSentence, brandAttentionBadge } from './attention';
import type { BrandAttention } from './attention';
import { BrandBadge } from './BrandBadge';
import styles from './Brands.module.css';

/** Marka detayı şeridi (PMarkaDetayKurulum, PMarkaDetayKullanim): her işaret bir satır. İşaret yoksa görünmez. */
export function AttentionBanner({ signs }: { signs: readonly BrandAttention[] }) {
  if (signs.length === 0) {
    return null;
  }

  return (
    <Banner tone="uyari">
      {signs.map((sign) => {
        const { title, text } = attentionSentence(sign);
        return (
          <span key={sign.reason}>
            <strong>{title}</strong> {text}
          </span>
        );
      })}
    </Banner>
  );
}

/** Markalar "Dikkat" hücresi; işaret yoksa çizgi. */
export function AttentionCell({ signs }: { signs: readonly BrandAttention[] }) {
  if (signs.length === 0) {
    return <span className={styles.dash}>—</span>;
  }

  return (
    <span className={styles.badges}>
      {signs.map((sign) => (
        <BrandBadge key={sign.reason} {...brandAttentionBadge(sign)} />
      ))}
    </span>
  );
}

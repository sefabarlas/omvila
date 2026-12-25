import { Badge, Banner } from '@omvila/ui-web/panel';
import cardStyles from '@/shared/Card.module.css';
import { PermissionButton } from '@/shared/PermissionButton';
import styles from './Brands.module.css';
import type { BrandDetail } from './labels';
import { shortDateTime } from './labels';
import { suspendedSinceText } from './suspension';

export type StatusDialog = 'suspend' | 'reopen';

/** PMarkaDetayAskida: kırmızı kilit şeridi; bütün sekmelerde görünür. */
export function SuspensionBanner({ suspension }: { suspension: BrandDetail['suspension'] }) {
  return suspension ? (
    <Banner tone="hata" icon="kilit">
      <span>
        <strong>Marka askıda.</strong> {suspendedSinceText(suspension.suspendedUtc)}
      </span>
    </Banner>
  ) : null;
}

/**
 * "Marka durumu" kartı (PMarkaDetay, PMarkaDetayYonetici, PMarkaDetayAskida, PMarkaDetayKurulum): "Askıya al" ve "Yeniden aç"
 * üst barda değil burada; Destek rolünde kilitli. Arşivdeki markada durum değişmez, kart görünmez.
 */
export function BrandStatusCard({
  brand,
  onOpen,
}: {
  brand: BrandDetail;
  onOpen: (dialog: StatusDialog) => void;
}) {
  if (brand.brandStatus === 'Archived') {
    return null;
  }

  const suspended = brand.brandStatus === 'Suspended';
  return (
    <section className={cardStyles.card} aria-labelledby="marka-durumu">
      <div className={cardStyles.cardHead}>
        <h2 id="marka-durumu" className={cardStyles.cardTitle}>
          Marka durumu
        </h2>
        <Badge tone={suspended ? 'hata' : 'basari'}>{suspended ? 'Askıda' : 'Açık'}</Badge>
      </div>
      {brand.suspension ? <SuspensionFacts suspension={brand.suspension} /> : null}
      <div className={styles.statusRow}>
        <p className={cardStyles.muted}>
          {suspended
            ? 'Var olan randevular ve hatırlatmaları sürüyor.'
            : brand.brandStatus === 'Onboarding'
              ? 'Panel ve OMVILA İşletme açık, kurulum sürüyor.'
              : 'Panel, OMVILA İşletme ve online rezervasyon çalışıyor.'}
        </p>
        <PermissionButton
          permission="platform.brands.manage"
          variant={suspended ? 'secondary' : 'danger'}
          onClick={() => {
            onOpen(suspended ? 'reopen' : 'suspend');
          }}
        >
          {suspended ? 'Yeniden aç' : 'Askıya al'}
        </PermissionButton>
      </div>
    </section>
  );
}

/** Denetim kaydından okunan satırlar (askıya alan, bildirim, iç neden) kayıt yoksa yazılmaz. */
function SuspensionFacts({ suspension }: { suspension: NonNullable<BrandDetail['suspension']> }) {
  const { suspendedUtc, suspendedByName, noticeGiven, messageToBrand, reason } = suspension;
  const rows: [string, string | null][] = [
    ['Askıya alındı', [shortDateTime(suspendedUtc), suspendedByName].filter(Boolean).join(' · ')],
    ['Bildirim', noticeGiven === null ? null : noticeGiven ? 'Önceden bildirildi' : 'Acil durum'],
    ['Salona yazılan not', messageToBrand],
    ['İç neden', reason],
  ];
  return (
    <dl className={`${styles.facts ?? ''} ${styles.statusFacts ?? ''}`}>
      {rows.map(([label, value]) =>
        value === null ? null : (
          <div key={label} className={styles.fact}>
            <dt>{label}</dt>
            <dd>{value}</dd>
          </div>
        ),
      )}
    </dl>
  );
}

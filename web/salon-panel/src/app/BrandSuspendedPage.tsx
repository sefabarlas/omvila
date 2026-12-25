import darkEmblemUrl from '@omvila/design-tokens/assets/logos/omvila-amblem-ters.svg';
import emblemUrl from '@omvila/design-tokens/assets/logos/omvila-amblem.svg';
import { formatDate, withYearSuffix } from '@omvila/ui-web/format';
import { Button } from '@omvila/ui-web/panel';
import { toBranchDate } from '@omvila/ui-web/time';
import { useQuery } from '@tanstack/react-query';
import { Calendar, Lock } from 'lucide-react';
import { useState } from 'react';
import { DataExportModal } from '@/features/settings/DataExportModal';
import { useApi } from './api-context';
import styles from './BrandSuspendedPage.module.css';
import { defaultTimeZone, supportEmail } from './config';
import { roleLabels } from './roles';
import { sessionQuery, useSession } from './session';
import { useSignOut } from './sign-out';

/** "20 Kasım 2026'dan beri" */
function sinceText(suspendedUtc: string): string {
  const day = toBranchDate(new Date(suspendedUtc), defaultTimeZone);
  const date = `${formatDate(day, 'dayMonth')} ${day.slice(0, 4)}`;
  return `${withYearSuffix(date, 'ablative').replace("'", '’')} beri`;
}

/**
 * Marka askıda (salon-paneli/HesapAskida, HesapAskidaPersonel): panelin yerine açılır. Sahip OMVILA'nın notunu görür,
 * yazar ve verilerini dışa aktarır; diğer roller işletme sahibine yönlendirilir. Pencereye dönülünce yeniden bakılır.
 */
export function BrandSuspendedPage() {
  const { session } = useSession();
  const signOut = useSignOut();
  const recheck = useQuery({ ...sessionQuery(useApi()), refetchOnWindowFocus: 'always' });
  const [exporting, setExporting] = useState(false);
  const owner = session.membership.role === 'Owner';
  const { suspension } = session;
  if (!suspension) {
    return null;
  }

  return (
    <main className={styles.page}>
      <div className={styles.logo}>
        <img className={styles.emblem} src={emblemUrl} alt="" />
        <img className={styles.emblemDark} src={darkEmblemUrl} alt="" />
        <span className={styles.wordmark}>OMVILA</span>
      </div>
      <div className={styles.card}>
        <div>
          <span className={styles.lock} aria-hidden="true">
            <Lock size={22} />
          </span>
          <h1 className={styles.title}>{owner ? 'Hesabınız askıda' : 'İşletme hesabı askıda'}</h1>
          <p className={styles.lead}>
            <strong>{session.brand.name}.</strong>{' '}
            {owner
              ? `Salon paneli, OMVILA İşletme ve online rezervasyon ${sinceText(suspension.suspendedUtc)} kapalı.`
              : 'Salon paneli ve OMVILA İşletme şu an kapalı; takviminiz açılamıyor. Ayrıntı için işletme sahibine danışın.'}
          </p>
        </div>
        {owner && suspension.messageToBrand ? (
          <div className={styles.note}>
            <h2>OMVILA’nın notu</h2>
            <p>{suspension.messageToBrand}</p>
          </div>
        ) : null}
        <div className={styles.records}>
          <Calendar size={16} aria-hidden="true" />
          <div>
            <strong>{owner ? 'Kayıtlarınız duruyor.' : 'Kayıtlar duruyor.'}</strong>
            <span>
              {owner
                ? 'Onaylı randevular ve hatırlatmaları sürüyor; müşterileriniz randevusunu iptal edebilir. Abonelik süreniz durdu.'
                : 'Onaylı randevular ve müşterilere giden hatırlatmalar sürüyor.'}
            </span>
          </div>
        </div>
        <div className={styles.actions}>
          {owner ? (
            <>
              <a className={styles.write} href={`mailto:${supportEmail}`}>
                OMVILA’ya yaz
              </a>
              <Button
                size="lg"
                onClick={() => {
                  setExporting(true);
                }}
              >
                Verileri dışa aktar
              </Button>
              <p className={styles.email}>{supportEmail}</p>
            </>
          ) : (
            <Button size="lg" loading={recheck.isFetching} onClick={() => void recheck.refetch()}>
              Yeniden dene
            </Button>
          )}
        </div>
      </div>
      <p className={styles.who}>
        {[session.user.fullName, roleLabels[session.membership.role]].filter(Boolean).join(' · ')}
        {' · '}
        <button type="button" onClick={() => void signOut()}>
          Oturumu kapat
        </button>
      </p>
      {exporting ? (
        <DataExportModal
          onClose={() => {
            setExporting(false);
          }}
        />
      ) : null}
    </main>
  );
}

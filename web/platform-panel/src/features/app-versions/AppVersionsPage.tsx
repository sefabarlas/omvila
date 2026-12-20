import { formatCount } from '@omvila/ui-web/format';
import { Banner, DataTable, Skeleton } from '@omvila/ui-web/panel';
import { useQuery } from '@tanstack/react-query';
import { Settings } from 'lucide-react';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import cardStyles from '@/shared/Card.module.css';
import { Page } from '@/shared/Page';
import { PermissionButton } from '@/shared/PermissionButton';
import { QueryState } from '@/shared/QueryState';
import { appVersionPoliciesQuery } from './api';
import type { AppVersionPolicy, AppVersionPolicyList } from './api';
import styles from './AppVersions.module.css';
import { EditAppVersionModal } from './EditAppVersionModal';
import { appNames, lastChangeText, platformNames } from './labels';

const cx = (...names: (string | false | undefined)[]) => names.filter(Boolean).join(' ');

/**
 * platform-paneli/PSurumler (T-183): uygulama ve platform başına en düşük ve önerilen sürüm. Bütün platform rolleri
 * görür (platform.app-versions.view); "Düzenle" yalnız Yönetici (platform.app-versions.manage), diğerlerinde kilitli.
 */
export function AppVersionsPage() {
  const api = useApi();
  const policies = useQuery(appVersionPoliciesQuery(api));
  const [editing, setEditing] = useState<AppVersionPolicy | null>(null);

  return (
    <Page title="Uygulama sürümleri" context="Mobil uygulamaların kabul edilen sürümleri">
      <div className={styles.content}>
        <Banner title="En düşük sürümün altındaki uygulama açılmaz, güncelleme ekranı gösterir.">
          Yükseltmeden önce yeni sürümün mağazada herkese açık olduğunu kontrol edin. Önerilen
          sürümün altındakilere kapatılabilir bir şerit çıkar.
        </Banner>
        <section className={cx(cardStyles.card, cardStyles.flush)} aria-labelledby="surum-baslik">
          <div className={cardStyles.cardHead}>
            <h2 id="surum-baslik" className={cardStyles.cardTitle}>
              Sürüm kuralları
            </h2>
          </div>
          <QueryState
            query={policies}
            loading={<Skeleton variant="block" height="calc(var(--bosluk-12) * 4)" />}
          >
            {(list) => <PoliciesTable list={list} onEdit={setEditing} />}
          </QueryState>
        </section>
      </div>
      {editing ? (
        <EditAppVersionModal
          policy={editing}
          deviceWindowDays={policies.data?.deviceWindowDays ?? 0}
          onRefresh={() => void policies.refetch()}
          onClose={() => {
            setEditing(null);
          }}
        />
      ) : null}
    </Page>
  );
}

function PoliciesTable({
  list,
  onEdit,
}: {
  list: AppVersionPolicyList;
  onEdit: (policy: AppVersionPolicy) => void;
}) {
  const label = (p: AppVersionPolicy) => `${appNames[p.app]} ${platformNames[p.platform]}`;
  return (
    <>
      <DataTable
        caption="Sürüm kuralları"
        rows={list.items}
        rowKey={(p) => `${p.app}-${p.platform}`}
        columns={[
          {
            key: 'app',
            label: 'Uygulama',
            render: (p) => <span className={styles.strong}>{appNames[p.app]}</span>,
          },
          { key: 'platform', label: 'Platform', render: (p) => platformNames[p.platform] },
          {
            key: 'minimum',
            label: 'En düşük sürüm',
            numeric: true,
            render: (p) => <span className={styles.strong}>{p.minimumVersion}</span>,
          },
          {
            key: 'recommended',
            label: 'Önerilen sürüm',
            numeric: true,
            render: (p) => p.recommendedVersion,
          },
          {
            key: 'below',
            label: 'Önerilenin altında',
            numeric: true,
            render: (p) => formatCount(p.devicesBelowRecommended),
          },
          {
            key: 'changed',
            label: 'Son değişiklik',
            render: (p) => <span className={styles.muted}>{lastChangeText(p)}</span>,
          },
          {
            key: 'edit',
            label: 'İşlem',
            hideLabel: true,
            align: 'right',
            render: (p) => (
              <PermissionButton
                size="sm"
                permission="platform.app-versions.manage"
                icon={<Settings size={14} aria-hidden="true" />}
                aria-label={`Düzenle: ${label(p)}`}
                onClick={() => {
                  onEdit(p);
                }}
              >
                Düzenle
              </PermissionButton>
            ),
          },
        ]}
      />
      <p className={styles.footnote}>
        {`Önerilenin altında: son ${formatCount(list.deviceWindowDays)} günde görülen ve önerilen sürümden eski cihaz sayısı. Değişiklikler denetim kaydına yazılır.`}
      </p>
    </>
  );
}

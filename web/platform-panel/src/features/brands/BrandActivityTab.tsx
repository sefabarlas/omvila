import { formatCount, formatDate } from '@omvila/ui-web/format';
import { Badge, DataTable, EmptyState } from '@omvila/ui-web/panel';
import { toBranchDate } from '@omvila/ui-web/time';
import { useInfiniteQuery, useQuery } from '@tanstack/react-query';
import { History } from 'lucide-react';
import type { ReactNode } from 'react';
import { useApi } from '@/app/api-context';
import { platformTimeZone } from '@/app/config';
import cardStyles from '@/shared/Card.module.css';
import { brandQuery, sessionsQuery } from './api';
import { AuditNote } from './AuditNote';
import { BrandCell } from './BrandCell';
import styles from './Brands.module.css';
import { shortDateTime } from './labels';
import type { BrandDetail, BrandDevice, BrandSession } from './labels';
import { PagedTab } from './PagedTab';

const roleLabels: Record<BrandSession['role'], string> = {
  Owner: 'İşletme sahibi',
  BranchManager: 'Şube yöneticisi',
  Staff: 'Personel',
};

const clientLabels: Record<BrandSession['client'], string> = {
  Web: 'Web',
  BusinessApp: 'İşletme uygulaması',
};

/** PMarkaDetayEtkinlik: son 30 günün girişleri ve OMVILA İşletme cihazları (T-185). */
export function BrandActivityTab({ brandId }: { brandId: string }) {
  const api = useApi();
  const query = useInfiniteQuery(sessionsQuery(api, brandId));
  const brand = useQuery(brandQuery(api, brandId)).data;
  const devices = query.data?.pages[0]?.devices ?? [];
  return (
    <PagedTab query={query}>
      {(rows, footer) => (
        <div className={styles.side}>
          {rows.length === 0 ? (
            <DataTable
              caption="Girişler"
              rows={[]}
              rowKey={String}
              columns={[]}
              empty={
                <EmptyState
                  icon={<History size={22} />}
                  title="Son 30 günde giriş yok"
                  description={emptyDescription(brand?.lastSignIn)}
                />
              }
            />
          ) : (
            <SessionsCard rows={rows} complete={!query.hasNextPage} footer={footer} />
          )}
          {devices.length > 0 ? <DevicesCard rows={devices} /> : null}
          <AuditNote>
            IP adresi ve telefon gösterilmez.
            {rows.length > 0
              ? ' Oturum; çıkışla, yetki değişince veya süresi dolunca kapanır.'
              : null}
          </AuditNote>
        </div>
      )}
    </PagedTab>
  );
}

function emptyDescription(lastSignIn: BrandDetail['lastSignIn']): string {
  const retention = 'Daha eski oturum kayıtları silinir.';
  if (!lastSignIn) {
    return retention;
  }

  const day = formatDate(
    toBranchDate(new Date(lastSignIn.signedInUtc), platformTimeZone),
    'dayMonth',
  );
  return `Son giriş ${day}, ${lastSignIn.fullName}. ${retention}`;
}

function TableCard({
  id,
  title,
  note,
  children,
}: {
  id: string;
  title: string;
  note: string;
  children: ReactNode;
}) {
  return (
    <section className={`${cardStyles.card ?? ''} ${cardStyles.flush ?? ''}`} aria-labelledby={id}>
      <div className={cardStyles.cardHead}>
        <h2 id={id} className={cardStyles.cardTitle}>
          {title}
        </h2>
        <span className={cardStyles.muted}>{note}</span>
      </div>
      {children}
    </section>
  );
}

function SessionsCard({
  rows,
  complete,
  footer,
}: {
  rows: readonly BrandSession[];
  /** Bütün sayfalar yüklendi; toplam ancak o zaman yazılır. */
  complete: boolean;
  footer: ReactNode;
}) {
  return (
    <TableCard
      id="marka-girisler"
      title="Girişler"
      note={complete ? `son 30 gün · ${formatCount(rows.length)} giriş` : 'son 30 gün'}
    >
      <DataTable
        caption="Girişler"
        rows={rows}
        rowKey={(session) => session.id}
        columns={[
          {
            key: 'person',
            label: 'Kişi',
            render: (session) => (
              <BrandCell name={session.fullName} detail={roleLabels[session.role]} />
            ),
          },
          { key: 'client', label: 'Nereden', render: (session) => clientLabels[session.client] },
          { key: 'in', label: 'Giriş', render: (session) => shortDateTime(session.signedInUtc) },
          {
            key: 'active',
            label: 'Son etkinlik',
            render: (session) => shortDateTime(session.lastActiveUtc),
          },
          {
            key: 'state',
            label: 'Oturum',
            render: (session) =>
              session.closedUtc ? (
                <Badge>{`Kapandı · ${shortDateTime(session.closedUtc)}`}</Badge>
              ) : (
                <Badge tone="marka">Açık</Badge>
              ),
          },
        ]}
        footer={footer}
      />
    </TableCard>
  );
}

function DevicesCard({ rows }: { rows: readonly BrandDevice[] }) {
  return (
    <TableCard id="marka-cihazlar" title="İşletme uygulaması cihazları" note="son 30 gün">
      <DataTable
        caption="İşletme uygulaması cihazları"
        rows={rows}
        rowKey={(device) =>
          `${device.fullName}-${device.platform}-${device.appVersion}-${device.lastSeenUtc}`
        }
        columns={[
          {
            key: 'platform',
            label: 'Cihaz',
            render: (device) => (device.platform === 'iOS' ? 'iPhone' : 'Android'),
          },
          { key: 'person', label: 'Kişi', render: (device) => device.fullName },
          { key: 'version', label: 'Uygulama sürümü', render: (device) => device.appVersion },
          {
            key: 'seen',
            label: 'Son görülme',
            render: (device) => shortDateTime(device.lastSeenUtc),
          },
        ]}
      />
    </TableCard>
  );
}

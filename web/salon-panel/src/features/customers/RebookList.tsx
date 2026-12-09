import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatPhone } from '@omvila/ui-web/format';
import {
  Badge,
  Button,
  DataTable,
  EmptyState,
  PersonCell,
  Skeleton,
  useToast,
} from '@omvila/ui-web/panel';
import { useInfiniteQuery } from '@tanstack/react-query';
import { useNavigate } from '@tanstack/react-router';
import { Check, ChevronRight, Phone } from 'lucide-react';
import { useApi } from '@/app/api-context';
import styles from './Customers.module.css';
import { dayLabel, lastVisitDetail, overdueLabel, usualIntervalLabel } from './labels';
import { rebookDueQuery, useMarkCustomerCalled } from './rebook-api';
import type { RebookDueCustomer } from './rebook-api';

/** Sayfa boyu: sözleşmedeki varsayılan (50). */
const pageSize = 50;

/**
 * Müşteriler › Tekrar zamanı (salon-paneli/MusterilerTekrar, MusterilerTekrarBos; dilim 7): olağan aralığını geçmiş, yaklaşan
 * randevusu olmayan müşteriler, gecikmeye göre sıralı. "Arandı" müşteriyi 14 gün listeden düşürür; OMVILA mesaj göndermez.
 * Satır müşteri kartını açar. Yalnız customer.phone.view ile gösterilir (çağıran denetler).
 */
export function RebookList({ today, onShowAll }: { today: string; onShowAll: () => void }) {
  const api = useApi();
  const navigate = useNavigate();
  const toast = useToast();
  const query = useInfiniteQuery(rebookDueQuery(api, pageSize));
  const markCalled = useMarkCustomerCalled();
  const rows = query.data?.pages.flatMap((page) => page.items) ?? [];
  const total = query.data?.pages[0]?.total ?? 0;

  const call = (row: RebookDueCustomer) => {
    markCalled.mutate(row.id, {
      onSuccess: () => {
        toast.show({ tone: 'basari', title: `${row.fullName} arandı olarak işaretlendi.` });
      },
      onError: (error) => {
        toast.show({
          tone: 'hata',
          title: 'İşaretlenemedi',
          message: errorMessage(error instanceof ApiProblem ? error.code : undefined),
        });
      },
    });
  };

  if (query.isPending) {
    return <Skeleton variant="block" height="320px" />;
  }

  if (query.isError) {
    return (
      <section className={styles.emptyCard} aria-label="Hata">
        <EmptyState
          headingLevel={2}
          title="Liste yüklenemedi"
          description={errorMessage(
            query.error instanceof ApiProblem ? query.error.code : undefined,
          )}
          actions={<Button onClick={() => void query.refetch()}>Tekrar dene</Button>}
        />
      </section>
    );
  }

  if (rows.length === 0) {
    return (
      <section className={styles.emptyCard} aria-label="Tekrar zamanı gelen müşteri yok">
        <EmptyState
          icon={<Phone size={24} />}
          headingLevel={2}
          title="Tekrar zamanı gelen müşteri yok"
          description="En az 3 kez gelmiş bir müşteri olağan aralığını geçtiğinde ve yaklaşan randevusu yoksa burada görünür. Aradığınız müşteriler 14 gün sonra yeniden listelenir."
          actions={<Button onClick={onShowAll}>Tüm müşterileri gör</Button>}
        />
      </section>
    );
  }

  return (
    <div className={styles.rebookBlock}>
      <div className={styles.rebookNote}>
        <Phone size={18} className={styles.rebookNoteIcon} aria-hidden="true" />
        <div>
          <p className={styles.rebookNoteTitle}>
            Olağan aralığını geçen, yaklaşan randevusu olmayan müşteriler
          </p>
          <p className={styles.rebookNoteText}>
            Arayıp randevu verin; OMVILA bu müşterilere mesaj göndermez. Aradığınızı işaretleyin,
            müşteri 14 gün listede görünmez.
          </p>
        </div>
      </div>
      <DataTable<RebookDueCustomer>
        caption="Tekrar zamanı gelen müşteriler"
        rows={rows}
        rowKey={(row) => row.id}
        onRowClick={(row) => {
          void navigate({ to: '/musteriler/$id', params: { id: row.id } });
        }}
        columns={[
          {
            key: 'customer',
            label: 'Müşteri',
            render: (row) => <PersonCell name={row.fullName} detail={formatPhone(row.phone)} />,
          },
          {
            key: 'lastVisit',
            label: 'Son ziyaret',
            render: (row) => (
              <span className={styles.stack}>
                <span>{dayLabel(row.lastVisitOn, today)}</span>
                <span className={styles.stackDetail}>
                  {lastVisitDetail(row.lastServiceNames, row.lastStaffNames)}
                </span>
              </span>
            ),
          },
          {
            key: 'interval',
            label: 'Olağan aralık',
            render: (row) => usualIntervalLabel(row.usualIntervalDays),
          },
          {
            key: 'overdue',
            label: 'Gecikme',
            render: (row) => <Badge tone="uyari">{overdueLabel(row.overdueDays)}</Badge>,
          },
          {
            key: 'visits',
            label: 'Ziyaret',
            numeric: true,
            render: (row) => String(row.visitCount),
          },
          {
            key: 'call',
            label: 'İşlem',
            hideLabel: true,
            align: 'right',
            render: (row) => (
              // Düğme satırın kart açma tıklamasını tetiklemez.
              <span
                onClick={(event) => {
                  event.stopPropagation();
                }}
                onKeyDown={(event) => {
                  event.stopPropagation();
                }}
                role="presentation"
              >
                <Button
                  size="sm"
                  icon={<Check size={16} aria-hidden="true" />}
                  aria-label={`Arandı, ${row.fullName}`}
                  loading={markCalled.isPending && markCalled.variables === row.id}
                  loadingLabel="İşaretleniyor…"
                  onClick={() => {
                    call(row);
                  }}
                >
                  Arandı
                </Button>
              </span>
            ),
          },
          {
            key: 'open',
            label: '',
            align: 'right',
            render: () => (
              <ChevronRight size={16} className={styles.rowChevron} aria-hidden="true" />
            ),
          },
        ]}
        footer={
          <div className={styles.footer}>
            <span>{`${String(total)} müşteri · gecikmeye göre sıralı`}</span>
            {query.hasNextPage ? (
              <Button
                size="sm"
                loading={query.isFetchingNextPage}
                loadingLabel="Yükleniyor…"
                onClick={() => void query.fetchNextPage()}
              >
                Daha fazla göster
              </Button>
            ) : null}
          </div>
        }
      />
    </div>
  );
}

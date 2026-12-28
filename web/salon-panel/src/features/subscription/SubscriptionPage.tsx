import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatDate, formatMoney } from '@omvila/ui-web/format';
import {
  Badge,
  BentoBlock,
  Button,
  DataTable,
  EmptyState,
  Skeleton,
  useToast,
} from '@omvila/ui-web/panel';
import { toBranchDate } from '@omvila/ui-web/time';
import { useInfiniteQuery, useQuery } from '@tanstack/react-query';
import { FileText, ReceiptText, Upload } from 'lucide-react';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import { defaultTimeZone, supportEmail } from '@/app/config';
import { SubscriptionBanner } from '@/app/SubscriptionBanner';
import { downloadFile } from '@/shared/download';
import settingsStyles from '@/features/settings/Settings.module.css';
import { SettingsLayout } from '@/features/settings/SettingsLayout';
import { fetchInvoicePdf, invoicesQuery, subscriptionPlansQuery, subscriptionQuery } from './api';
import type { SubscriptionDetail, SubscriptionInvoice } from './api';
import {
  branchDetail,
  cycle,
  invoicePeriod,
  invoiceStatus,
  planDetail,
  planMissing,
  staffDetail,
} from './labels';
import { NotifyTransferModal } from './NotifyTransferForm';
import { PlanSelectModal } from './PlanSelectModal';
import styles from './Subscription.module.css';
import { TransferDetails } from './TransferDetails';

/**
 * Ayarlar → Abonelik ve fatura (salon-paneli/AyarlarAbonelik; subscription.manage, yalnız Owner). Kartla ödeme (T-06)
 * olmadığı için "Kartla öde" bölümü ve üst bardaki "Ödeme yöntemini kaydet" yoktur; ödeme havaleyle (T-125).
 */
export function SubscriptionPage() {
  const api = useApi();
  const query = useQuery(subscriptionQuery(api));

  return (
    <SettingsLayout context="OMVILA aboneliği" hideSubscriptionBanner>
      {query.isPending ? (
        <Skeleton variant="block" height="320px" />
      ) : query.isError ? (
        <EmptyState
          title="Abonelik bilgisi yüklenemedi"
          description={errorMessage(
            query.error instanceof ApiProblem ? query.error.code : undefined,
          )}
          actions={<Button onClick={() => void query.refetch()}>Tekrar dene</Button>}
        />
      ) : (
        <SubscriptionContent detail={query.data} onRefresh={() => void query.refetch()} />
      )}
    </SettingsLayout>
  );
}

function SubscriptionContent({
  detail,
  onRefresh,
}: {
  detail: SubscriptionDetail;
  onRefresh: () => void;
}) {
  const [notifying, setNotifying] = useState(false);
  const missing = planMissing(detail);
  // Plan seçilmediyse deneme planının sınırları salonun sınırı gibi yazılmaz (T-192).
  const staffSub = missing ? 'etkin personel' : staffDetail(detail.staff);
  const pending = detail.pendingNotice;

  return (
    <>
      <SubscriptionBanner
        subscription={detail}
        timeZone={defaultTimeZone}
        manages
        canPay
        onSubscriptionPage
        planMissing={missing}
      />
      <div className={styles.cards}>
        <BentoBlock
          label="Plan"
          value={missing ? 'Seçilmedi' : detail.plan.name}
          sub={planDetail(detail)}
          tone="marka"
        />
        <BentoBlock
          label="Şube"
          value={String(detail.branches.count)}
          sub={missing ? 'etkin şube' : branchDetail(detail.branches)}
        />
        <BentoBlock
          label="Personel"
          value={String(detail.staff.count)}
          {...(staffSub ? { sub: staffSub } : {})}
        />
      </div>
      <PlanCard detail={detail} onRefresh={onRefresh} />
      <InvoicesCard />
      <section className={settingsStyles.card} aria-labelledby="havale-ile-ode">
        <div className={settingsStyles.cardHead}>
          <h2 id="havale-ile-ode" className={settingsStyles.cardTitle}>
            Havale / EFT ile öde
          </h2>
        </div>
        {missing && !pending ? (
          <p className={settingsStyles.cardText}>
            Önce planınızı seçin; ödeyeceğiniz tutar ve havale bilgisi burada görünür.
          </p>
        ) : (
          <TransferDetails
            account={detail.omvilaBankAccount}
            transferCode={detail.transferCode}
            amount={detail.amountDue}
          />
        )}
        {pending ? (
          <p className={styles.pending} role="status">
            <Badge tone="bilgi">Eşleştirme bekliyor</Badge>
            {`Havale ${formatDate(toBranchDate(new Date(pending.notifiedUtc), defaultTimeZone), 'dayMonth')} tarihinde bildirildi; ekibimiz banka hareketiyle eşleştirince aboneliğiniz etkinleşir.`}
          </p>
        ) : !missing && detail.omvilaBankAccount ? (
          <>
            <p className={settingsStyles.cardText}>
              Açıklamaya kodu yazmayı unutmayın. Gönderdiyseniz bildirin; ekibimiz banka hareketiyle
              eşleştirince aboneliğiniz etkinleşir.
            </p>
            <div>
              <Button
                icon={<Upload size={16} aria-hidden="true" />}
                onClick={() => {
                  setNotifying(true);
                }}
              >
                Havaleyi bildir (dekont isteğe bağlı)
              </Button>
            </div>
          </>
        ) : null}
      </section>
      <NotifyTransferModal
        open={notifying}
        onClose={() => {
          setNotifying(false);
        }}
      />
    </>
  );
}

/**
 * Plan kartı (AyarlarAbonelikPlanYok, AyarlarAbonelikPlanSecili, AyarlarAbonelik; T-192): ilk ödemeye kadar salon planını
 * seçer veya değiştirir; sonrasında değişikliği OMVILA ekibi yapar. Sunucu planChangeable vermiyorsa kart görünmez.
 */
function PlanCard({ detail, onRefresh }: { detail: SubscriptionDetail; onRefresh: () => void }) {
  const api = useApi();
  const [selecting, setSelecting] = useState(false);
  const missing = planMissing(detail);
  const plans = useQuery({
    ...subscriptionPlansQuery(api),
    enabled: detail.planChangeable === true && !missing,
  });
  if (detail.planChangeable === undefined || detail.status === 'Cancelled') {
    return null;
  }

  const waiting = detail.pendingNotice !== null;
  const plan = plans.data?.items.find((item) => item.code === detail.plan.code);
  const price = detail.billingCycle === 'Yearly' ? plan?.yearlyPrice : plan?.monthlyPrice;
  const priceText = price
    ? `${detail.billingCycle === 'Yearly' ? 'Yılda' : 'Ayda'} ${formatMoney(price)} + KDV. `
    : '';
  const invoiceText = detail.hasOpenInvoice
    ? 'Kesilmiş faturanız değişmez; yeni plan sonraki faturadan uygulanır. '
    : '';
  const text = missing
    ? detail.status === 'Trialing'
      ? 'Plan seçmezseniz fatura kesilmez; deneme bitince hatırlatma süresi başlar, sonra panel salt okunur olur ve online randevu kapanır.'
      : 'Henüz fatura kesilmedi. Planınızı seçince faturanız kesilir; havale ile ödeyebilirsiniz.'
    : waiting
      ? 'Havaleniz eşleştirilirken plan değiştirilemez.'
      : detail.planChangeable
        ? `${priceText}${invoiceText}İlk ödemenize kadar planınızı değiştirebilirsiniz.`
        : 'Plan değişikliğini OMVILA ekibi yapar.';

  return (
    <section className={settingsStyles.card} aria-labelledby="plan-karti">
      <div className={styles.planCard}>
        <div className={styles.planCardText}>
          <h2 id="plan-karti" className={settingsStyles.cardTitle}>
            {missing ? 'Plan seçin' : 'Planınız'}
          </h2>
          {missing ? null : (
            <p className={styles.planCardName}>
              {`${detail.plan.name} · ${cycle[detail.billingCycle]}`}
            </p>
          )}
          <p className={settingsStyles.cardText}>{text}</p>
        </div>
        {detail.planChangeable ? (
          <Button
            variant={missing ? 'primary' : 'secondary'}
            onClick={() => {
              setSelecting(true);
            }}
          >
            {missing ? 'Plan seç' : 'Planı değiştir'}
          </Button>
        ) : waiting ? null : (
          <a className={styles.contact} href={`mailto:${supportEmail}`}>
            OMVILA&apos;ya yaz
          </a>
        )}
      </div>
      <PlanSelectModal
        open={selecting}
        detail={detail}
        onClose={() => {
          setSelecting(false);
        }}
        onRefresh={onRefresh}
      />
    </section>
  );
}

function InvoicesCard() {
  const api = useApi();
  const toast = useToast();
  const query = useInfiniteQuery(invoicesQuery(api));
  const [downloading, setDownloading] = useState<string | null>(null);
  const rows = query.data?.pages.flatMap((page) => page.items) ?? [];

  const download = async (invoice: SubscriptionInvoice) => {
    setDownloading(invoice.id);
    try {
      const { blob, fileName } = await fetchInvoicePdf(api, invoice.id);
      downloadFile(blob, fileName ?? `${invoice.invoiceNumber}.pdf`);
    } catch (error) {
      toast.show({
        tone: 'hata',
        title: errorMessage(error instanceof ApiProblem ? error.code : undefined),
      });
    } finally {
      setDownloading(null);
    }
  };

  return (
    <section className={styles.tableCard} aria-labelledby="faturalar">
      <div className={styles.tableHead}>
        <h2 id="faturalar" className={settingsStyles.cardTitle}>
          Faturalar
        </h2>
        <span className={settingsStyles.cardText}>e-Arşiv değil, bilgi amaçlı</span>
      </div>
      {query.isPending ? (
        <Skeleton variant="block" height="120px" />
      ) : query.isError ? (
        <EmptyState
          headingLevel={3}
          title="Faturalar yüklenemedi"
          description={errorMessage(
            query.error instanceof ApiProblem ? query.error.code : undefined,
          )}
          actions={<Button onClick={() => void query.refetch()}>Tekrar dene</Button>}
        />
      ) : (
        <DataTable<SubscriptionInvoice>
          caption="Faturalar"
          rows={rows}
          rowKey={(row) => row.id}
          empty={
            <EmptyState
              icon={<ReceiptText size={24} />}
              headingLevel={3}
              title="Henüz fatura yok"
              description="Fatura kesildiğinde burada görünür ve PDF olarak indirilebilir."
            />
          }
          columns={[
            { key: 'no', label: 'No', render: (row) => row.invoiceNumber },
            { key: 'period', label: 'Dönem', render: (row) => invoicePeriod(row) },
            {
              key: 'total',
              label: 'Tutar',
              align: 'right',
              numeric: true,
              render: (row) => <strong>{formatMoney(row.total)}</strong>,
            },
            {
              key: 'status',
              label: 'Durum',
              render: (row) => (
                <Badge tone={invoiceStatus[row.status].tone}>
                  {invoiceStatus[row.status].label}
                </Badge>
              ),
            },
            {
              key: 'pdf',
              label: 'PDF',
              hideLabel: true,
              align: 'right',
              render: (row) => (
                <Button
                  size="sm"
                  variant="ghost"
                  icon={<FileText size={14} aria-hidden="true" />}
                  aria-label={`${row.invoiceNumber} PDF indir`}
                  loading={downloading === row.id}
                  loadingLabel="İndiriliyor…"
                  onClick={() => void download(row)}
                >
                  PDF
                </Button>
              ),
            },
          ]}
          {...(query.hasNextPage
            ? {
                footer: (
                  <Button
                    size="sm"
                    loading={query.isFetchingNextPage}
                    loadingLabel="Yükleniyor…"
                    onClick={() => void query.fetchNextPage()}
                  >
                    Daha fazla göster
                  </Button>
                ),
              }
            : {})}
        />
      )}
    </section>
  );
}

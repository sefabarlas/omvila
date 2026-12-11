import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatCount, formatMoney } from '@omvila/ui-web/format';
import {
  Badge,
  Bento,
  BentoBlock,
  Button,
  DataTable,
  EmptyState,
  FilterChips,
  Skeleton,
  TextField,
} from '@omvila/ui-web/panel';
import { branchToday, toBranchDate } from '@omvila/ui-web/time';
import { keepPreviousData, useInfiniteQuery } from '@tanstack/react-query';
import { Gift, Plus, Search } from 'lucide-react';
import { useEffect, useState } from 'react';
import { useApi } from '@/app/api-context';
import { useSelectedBranch } from '@/app/branch';
import { useClock } from '@/app/clock';
import { defaultTimeZone } from '@/app/config';
import { useSession } from '@/app/session';
import { shortDate } from '@/features/customers/labels';
import { Page } from '@/shared/Page';
import { giftVouchersQuery } from './api';
import type { GiftVoucherFilter, GiftVoucherListSummary, GiftVoucherSummary } from './api';
import { GiftVoucherDrawer } from './GiftVoucherDrawer';
import styles from './GiftVouchers.module.css';
import {
  codeQuery,
  expiringSoonDays,
  giftVoucherFilters,
  giftVoucherStatusBadge,
  isExpiringSoon,
  shownLabel,
} from './labels';
import { SellGiftVoucherModal } from './SellGiftVoucherModal';

const searchDelayMs = 300;

/**
 * Kasa › Hediye çekleri (salon-paneli/HediyeCekleri, HediyeCekleriBos; dilim-09 KK12; payment.collect): dört blok,
 * durum süzgeci (varsayılan Aktif), kod araması, tablo; satıra tıklayınca yan panel (HediyeCekiDetay). "Hediye çeki
 * sat" seçili şubede satar; çek markanın bütün şubelerinde geçerlidir. Liste çağıranın şube kapsamındadır.
 */
export function GiftVouchersPage() {
  const api = useApi();
  const clock = useClock();
  const { session } = useSession();
  const { branchId: selected } = useSelectedBranch();
  const branchId = selected ?? session.branches[0]?.id ?? '';
  const branchName = session.branches.find((b) => b.id === branchId)?.name ?? '';
  const today = branchToday(clock, defaultTimeZone);
  const [filter, setFilter] = useState<GiftVoucherFilter>('Active');
  const [text, setText] = useState('');
  const [q, setQ] = useState('');
  const [selling, setSelling] = useState(false);
  const [openId, setOpenId] = useState<string | null>(null);
  useEffect(() => {
    const timer = setTimeout(() => {
      setQ(codeQuery(text));
    }, searchDelayMs);
    return () => {
      clearTimeout(timer);
    };
  }, [text]);
  const query = useInfiniteQuery({
    ...giftVouchersQuery(api, filter, q),
    placeholderData: keepPreviousData,
  });
  // Boş hâl yalnız hiç çek yokken: Aktif liste boşsa Tümü'ne de bakılır.
  const firstEmpty = query.data?.pages[0]?.items.length === 0 && filter === 'Active' && q === '';
  const all = useInfiniteQuery({ ...giftVouchersQuery(api, 'All', ''), enabled: firstEmpty });
  const none = firstEmpty && all.data?.pages[0]?.items.length === 0;
  const rows = query.data?.pages.flatMap((page) => page.items) ?? [];
  const summary = query.data?.pages[0]?.summary;

  const sellButton = (
    <Button
      variant="primary"
      icon={<Plus size={16} aria-hidden="true" />}
      disabled={branchId === ''}
      onClick={() => {
        setSelling(true);
      }}
    >
      Hediye çeki sat
    </Button>
  );

  return (
    <Page
      title="Hediye çekleri"
      context={[`Kasa › ${branchName}`, ...(none ? [] : ['bütün şubelerde geçerli'])].join(' · ')}
      action={sellButton}
    >
      {selling ? (
        <SellGiftVoucherModal
          branchId={branchId}
          branchName={branchName}
          onClose={() => {
            setSelling(false);
          }}
        />
      ) : null}
      {openId ? (
        <GiftVoucherDrawer
          giftVoucherId={openId}
          onClose={() => {
            setOpenId(null);
          }}
        />
      ) : null}
      {query.isPending || (firstEmpty && all.isPending) ? (
        <>
          <Skeleton variant="block" height="120px" />
          <Skeleton variant="block" height="320px" />
        </>
      ) : query.isError ? (
        <section className={styles.card} aria-label="Hata">
          <EmptyState
            headingLevel={2}
            title="Hediye çekleri yüklenemedi"
            description={errorMessage(
              query.error instanceof ApiProblem ? query.error.code : undefined,
            )}
            actions={<Button onClick={() => void query.refetch()}>Tekrar dene</Button>}
          />
        </section>
      ) : none ? (
        <section className={styles.card} aria-label="Hediye çeki yok">
          <EmptyState
            icon={<Gift size={24} />}
            headingLevel={2}
            title="Henüz hediye çeki yok"
            description="Hediye çekini salonda satarsınız, tahsilat bugünkü kasaya yazılır. Müşteri kodu randevusunun ödemesinde verir; çek online satılmaz ve kullanılmaz."
            actions={sellButton}
          />
        </section>
      ) : (
        <>
          {summary ? <SummaryBlocks summary={summary} /> : null}
          <div className={styles.toolbar}>
            <FilterChips<GiftVoucherFilter>
              legend="Hediye çeki durumu"
              name="hediye-ceki-suzgec"
              options={giftVoucherFilters}
              value={filter}
              onChange={setFilter}
            />
            <TextField
              label="Kod ara"
              hideLabel
              type="search"
              placeholder="Kod ara"
              autoComplete="off"
              icon={<Search size={16} />}
              className={styles.search}
              value={text}
              onChange={(event) => {
                setText(event.target.value);
              }}
            />
          </div>
          <DataTable<GiftVoucherSummary>
            caption="Hediye çekleri"
            rows={rows}
            rowKey={(v) => v.id}
            onRowClick={(v) => {
              setOpenId(v.id);
            }}
            empty={
              <EmptyState
                icon={<Gift size={24} />}
                headingLevel={3}
                title={q ? `"${text.trim()}" koduyla çek yok` : 'Bu süzgeçte çek yok'}
                description="Satılan çekler, kalan bakiye ve son günleriyle burada görünür."
              />
            }
            columns={[
              {
                key: 'code',
                label: 'Kod',
                render: (v) => <strong className={styles.code}>{v.displayCode}</strong>,
              },
              {
                key: 'amount',
                label: 'Tutar',
                numeric: true,
                render: (v) => formatMoney(v.amount),
              },
              {
                key: 'balance',
                label: 'Kalan',
                numeric: true,
                render: (v) => <strong>{formatMoney(v.balance)}</strong>,
              },
              {
                key: 'sold',
                label: 'Satış',
                render: (v) => shortDate(toBranchDate(new Date(v.soldUtc), defaultTimeZone)),
              },
              {
                key: 'expires',
                label: 'Son gün',
                render: (v) => (
                  <span
                    className={
                      isExpiringSoon(v.status, v.expiresOn, today) ? styles.expiring : undefined
                    }
                  >
                    {`${shortDate(v.expiresOn)} ${v.expiresOn.slice(0, 4)}`}
                  </span>
                ),
              },
              {
                key: 'purchaser',
                label: 'Satın alan',
                render: (v) => (v.purchaser ? <strong>{v.purchaser.fullName}</strong> : '—'),
              },
              {
                key: 'status',
                label: 'Durum',
                render: (v) => {
                  const badge = giftVoucherStatusBadge(v.status);
                  return <Badge tone={badge.tone}>{badge.label}</Badge>;
                },
              },
            ]}
            footer={
              <div className={styles.footer}>
                <span>{shownLabel(rows.length, filter)}</span>
                {query.hasNextPage ? (
                  <Button
                    size="sm"
                    loading={query.isFetchingNextPage}
                    loadingLabel="Yükleniyor…"
                    onClick={() => void query.fetchNextPage()}
                  >
                    Daha fazla göster
                  </Button>
                ) : (
                  <span>
                    Çek salonda satılır ve yalnız randevu ödemesinde kullanılır; online satılmaz.
                  </span>
                )}
              </div>
            }
          />
        </>
      )}
    </Page>
  );
}

function SummaryBlocks({ summary }: { summary: GiftVoucherListSummary }) {
  return (
    <Bento label="Hediye çeki özeti">
      <BentoBlock
        tone="marka"
        label="Aktif çek"
        value={formatCount(summary.activeCount)}
        sub={`toplam bakiye ${formatMoney(summary.activeBalance)}`}
      />
      <BentoBlock
        label="Bu ay satılan"
        value={formatCount(summary.soldThisMonthCount)}
        sub={formatMoney(summary.soldThisMonthAmount)}
      />
      <BentoBlock
        tone="kum"
        label="Süresi yaklaşan"
        value={formatCount(summary.expiringSoonCount)}
        sub={`${String(expiringSoonDays)} gün içinde bitiyor`}
      />
      <BentoBlock
        label="Bu ay kullanılan"
        value={formatMoney(summary.redeemedThisMonth)}
        sub="randevu ödemelerinde"
      />
    </Bento>
  );
}

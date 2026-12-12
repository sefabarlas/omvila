import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatCount, formatDate, formatMoney } from '@omvila/ui-web/format';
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
import { toBranchDate } from '@omvila/ui-web/time';
import { useNavigate } from '@tanstack/react-router';
import { keepPreviousData, useInfiniteQuery } from '@tanstack/react-query';
import { ListChecks, Package, Plus, ReceiptText, Search } from 'lucide-react';
import { useEffect, useState } from 'react';
import { useApi } from '@/app/api-context';
import { useSelectedBranch } from '@/app/branch';
import { defaultTimeZone } from '@/app/config';
import { useSession } from '@/app/session';
import { Page } from '@/shared/Page';
import { productsQuery } from './api';
import type { ProductListFilter, ProductListSummary, ProductSummary } from './api';
import { productFilters, stockBadge, units } from './labels';
import { ProductDrawer } from './ProductDrawer';
import { ProductFormModal } from './ProductFormModal';
import { SellProductsModal } from './SellProductsModal';
import styles from './Products.module.css';

const searchDelayMs = 300;

/**
 * Kasa › Ürünler (salon-paneli/Urunler, UrunlerBos; dilim-11 KK14; payment.collect): dört blok, süzgeç (Tümü, Azalan,
 * Tükendi, Arşiv), ad veya barkod araması, tablo; satıra tıklayınca yan panel (UrunDetay). Stok seçili şube içindir.
 * "Ürün ekle" yalnız product.manage, "Stok sayımı" stock.manage.
 */
export function ProductsPage() {
  const api = useApi();
  const navigate = useNavigate();
  const { session, can } = useSession();
  const { branchId: selected } = useSelectedBranch();
  const branchId = selected ?? session.branches[0]?.id ?? '';
  const branchName = session.branches.find((b) => b.id === branchId)?.name ?? '';
  const [filter, setFilter] = useState<ProductListFilter>('All');
  const [text, setText] = useState('');
  const [q, setQ] = useState('');
  const [adding, setAdding] = useState(false);
  const [selling, setSelling] = useState(false);
  const [openId, setOpenId] = useState<string | null>(null);
  useEffect(() => {
    const timer = setTimeout(() => {
      setQ(text.trim());
    }, searchDelayMs);
    return () => {
      clearTimeout(timer);
    };
  }, [text]);
  const query = useInfiniteQuery({
    ...productsQuery(api, branchId, filter, q),
    placeholderData: keepPreviousData,
  });
  const rows = query.data?.pages.flatMap((page) => page.items) ?? [];
  const summary = query.data?.pages[0]?.summary;
  // Boş hâl yalnız şubede aktif ürün yokken (UrunlerBos); yalnız arşivli ürün varsa da gösterilir.
  const none = summary?.activeCount === 0 && filter === 'All' && q === '' && rows.length === 0;

  const addButton = can('product.manage') ? (
    <Button
      variant={none ? 'primary' : 'secondary'}
      icon={<Plus size={16} aria-hidden="true" />}
      onClick={() => {
        setAdding(true);
      }}
    >
      Ürün ekle
    </Button>
  ) : null;

  return (
    <Page
      title="Ürünler"
      context={none ? `Kasa › ${branchName}` : `Kasa › ${branchName} · stok bu şube için`}
      action={
        <div className={styles.actions}>
          {can('stock.manage') && !none ? (
            <Button
              icon={<ListChecks size={16} aria-hidden="true" />}
              onClick={() => {
                void navigate({ to: '/kasa/urunler/sayim' });
              }}
            >
              Stok sayımı
            </Button>
          ) : null}
          {addButton}
          {none ? null : (
            <Button
              variant="primary"
              icon={<ReceiptText size={16} aria-hidden="true" />}
              onClick={() => {
                setSelling(true);
              }}
            >
              Ürün sat
            </Button>
          )}
        </div>
      }
    >
      {adding ? (
        <ProductFormModal
          branchId={branchId}
          branchName={branchName}
          onClose={() => {
            setAdding(false);
          }}
        />
      ) : null}
      {selling ? (
        <SellProductsModal
          branchId={branchId}
          onClose={() => {
            setSelling(false);
          }}
        />
      ) : null}
      {openId ? (
        <ProductDrawer
          productId={openId}
          branchId={branchId}
          branchName={branchName}
          onClose={() => {
            setOpenId(null);
          }}
        />
      ) : null}
      {query.isPending ? (
        <>
          <Skeleton variant="block" height="120px" />
          <Skeleton variant="block" height="320px" />
        </>
      ) : query.isError ? (
        <section className={styles.card} aria-label="Hata">
          <EmptyState
            headingLevel={2}
            title="Ürünler yüklenemedi"
            description={errorMessage(
              query.error instanceof ApiProblem ? query.error.code : undefined,
            )}
            actions={<Button onClick={() => void query.refetch()}>Tekrar dene</Button>}
          />
        </section>
      ) : none ? (
        <section className={styles.card} aria-label="Ürün yok">
          <EmptyState
            icon={<Package size={24} />}
            headingLevel={2}
            title="Henüz ürün yok"
            description="Salonda sattığınız ürünleri ekleyin. Stok her şube için ayrı tutulur; satış kasaya kalem olarak yazılır ve stoktan düşer. Ürün online satılmaz."
            actions={addButton}
          />
        </section>
      ) : (
        <>
          {summary ? <SummaryBlocks summary={summary} /> : null}
          <div className={styles.toolbar}>
            <FilterChips<ProductListFilter>
              legend="Ürün süzgeci"
              name="urun-suzgec"
              options={productFilters(summary)}
              value={filter}
              onChange={setFilter}
            />
            <TextField
              label="Ürün adı veya barkod"
              hideLabel
              type="search"
              placeholder="Ürün adı veya barkod"
              autoComplete="off"
              icon={<Search size={16} />}
              className={styles.search}
              value={text}
              onChange={(event) => {
                setText(event.target.value);
              }}
            />
          </div>
          <DataTable<ProductSummary>
            caption="Ürünler"
            rows={rows}
            rowKey={(p) => p.id}
            onRowClick={(p) => {
              setOpenId(p.id);
            }}
            empty={
              <EmptyState
                icon={<Package size={24} />}
                headingLevel={3}
                title={q ? `"${q}" ile ürün yok` : 'Bu süzgeçte ürün yok'}
                description="Ürünler fiyatı, bu şubedeki stoğu ve bu ay satılan adetle burada görünür."
              />
            }
            columns={[
              {
                key: 'name',
                label: 'Ürün',
                render: (p) => (
                  <span className={styles.nameCell}>
                    <strong>{p.name}</strong>
                    {p.manufacturer ? <span className={styles.muted}>{p.manufacturer}</span> : null}
                  </span>
                ),
              },
              { key: 'price', label: 'Fiyat', numeric: true, render: (p) => formatMoney(p.price) },
              {
                key: 'stock',
                label: `Stok · ${branchName}`,
                numeric: true,
                render: (p) => (
                  <strong className={styles[`stock${p.stockStatus}`]}>
                    {units(p.stockQuantity)}
                  </strong>
                ),
              },
              {
                key: 'status',
                label: 'Durum',
                render: (p) => {
                  const badge = stockBadge(p.stockStatus);
                  return <Badge tone={badge.tone}>{badge.label}</Badge>;
                },
              },
              {
                key: 'sold',
                label: 'Bu ay satılan',
                numeric: true,
                render: (p) =>
                  p.soldThisMonthQuantity > 0 ? formatCount(p.soldThisMonthQuantity) : '—',
              },
            ]}
            footer={
              <div className={styles.footer}>
                <span>{`${formatCount(rows.length)} ürün gösteriliyor`}</span>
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
                    Ürün yalnız salonda satılır; fiş ve faturayı kendi kasanızdan kesersiniz.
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

function SummaryBlocks({ summary }: { summary: ProductListSummary }) {
  return (
    <Bento label="Ürün özeti">
      <BentoBlock
        tone="marka"
        label="Aktif ürün"
        value={formatCount(summary.activeCount)}
        sub={`stokta ${units(summary.stockQuantity)}`}
      />
      <BentoBlock
        label="Bu ay satılan"
        value={units(summary.soldThisMonthQuantity)}
        sub={formatMoney(summary.soldThisMonthAmount)}
      />
      <BentoBlock
        tone="kum"
        label="Azalan stok"
        value={formatCount(summary.lowStockCount)}
        sub={`${formatCount(summary.outOfStockCount)} ürün tükendi`}
      />
      <BentoBlock
        label="Son sayım"
        value={
          summary.lastCountedUtc
            ? formatDate(
                toBranchDate(new Date(summary.lastCountedUtc), defaultTimeZone),
                'dayMonthShort',
              )
            : '—'
        }
        sub={summary.lastCountedUtc ? (summary.lastCountedByName ?? '') : 'henüz sayım yok'}
      />
    </Bento>
  );
}

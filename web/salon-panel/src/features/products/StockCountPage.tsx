import { ApiProblem, idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatCount, formatDate } from '@omvila/ui-web/format';
import { Banner, Button, EmptyState, Skeleton, useToast } from '@omvila/ui-web/panel';
import { toBranchDate } from '@omvila/ui-web/time';
import { useInfiniteQuery } from '@tanstack/react-query';
import { useNavigate } from '@tanstack/react-router';
import { Check } from 'lucide-react';
import { useEffect, useState } from 'react';
import { useApi } from '@/app/api-context';
import { useSelectedBranch } from '@/app/branch';
import { defaultTimeZone } from '@/app/config';
import { useSession } from '@/app/session';
import { Page } from '@/shared/Page';
import { productsQuery, useRecordStockCount } from './api';
import { signed, units } from './labels';
import styles from './Products.module.css';

/**
 * Stok sayımı (salon-paneli/StokSayimi; stock.manage): seçili şubenin aktif ürünleri, "Sistemde" ve "Sayılan"; boş
 * satır sayılmamış sayılır ve gönderilmez. Sağda özet (sayılan, düzeltilecek, eksik, fazla, son sayım). Fark olan
 * ürünlere sunucu sayım düzeltmesi yazar.
 */
export function StockCountPage() {
  const api = useApi();
  const navigate = useNavigate();
  const toast = useToast();
  const { session } = useSession();
  const { branchId: selected } = useSelectedBranch();
  const branchId = selected ?? session.branches[0]?.id ?? '';
  const branchName = session.branches.find((b) => b.id === branchId)?.name ?? '';
  const query = useInfiniteQuery(productsQuery(api, branchId, 'All', ''));
  const record = useRecordStockCount();
  const [key] = useState(() => idempotencyKey()['Idempotency-Key']);
  const [counted, setCounted] = useState<Record<string, string>>({});
  const [problem, setProblem] = useState<string | null>(null);
  // Sayım bütün aktif ürünleri ister: sonraki sayfalar da yüklenir.
  useEffect(() => {
    if (query.hasNextPage && !query.isFetchingNextPage) {
      void query.fetchNextPage();
    }
  }, [query]);
  const products = query.data?.pages.flatMap((page) => page.items) ?? [];
  const summary = query.data?.pages[0]?.summary;
  const lines = products.flatMap((p) => {
    const text = counted[p.id]?.trim() ?? '';
    return /^\d+$/.test(text) ? [{ product: p, countedQuantity: Number(text) }] : [];
  });
  const deltas = lines.map((l) => l.countedQuantity - l.product.stockQuantity);
  const missing = deltas.filter((d) => d < 0).reduce((a, d) => a + d, 0);
  const extra = deltas.filter((d) => d > 0).reduce((a, d) => a + d, 0);
  const back = () => void navigate({ to: '/kasa/urunler' });

  const submit = () => {
    setProblem(null);
    if (lines.length === 0) {
      setProblem('En az bir ürünün raftaki adedini girin.');
      return;
    }

    record.mutate(
      {
        key,
        body: {
          branchId,
          lines: lines.map((l) => ({
            productId: l.product.id,
            countedQuantity: l.countedQuantity,
          })),
        },
      },
      {
        onSuccess: (result) => {
          const fixed = result.lines.filter((l) => l.delta !== 0).length;
          toast.show({
            title: 'Sayım kaydedildi',
            message:
              fixed > 0 ? `${formatCount(fixed)} ürüne sayım düzeltmesi yazıldı` : 'Fark yok',
          });
          back();
        },
        onError: (failure) => {
          setProblem(errorMessage(failure instanceof ApiProblem ? failure.code : undefined));
        },
      },
    );
  };

  return (
    <Page
      title="Stok sayımı"
      context={`Kasa › Ürünler › ${branchName}`}
      action={
        <div className={styles.actions}>
          <Button onClick={back}>Vazgeç</Button>
          <Button
            variant="primary"
            icon={<Check size={16} aria-hidden="true" />}
            loading={record.isPending}
            loadingLabel="Kaydediliyor…"
            disabled={products.length === 0}
            onClick={submit}
          >
            Sayımı kaydet
          </Button>
        </div>
      }
    >
      {problem ? <Banner tone="hata" title={problem} /> : null}
      {query.isPending ? (
        <Skeleton variant="block" height="320px" />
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
      ) : products.length === 0 ? (
        <section className={styles.card} aria-label="Ürün yok">
          <EmptyState
            headingLevel={2}
            title="Sayılacak ürün yok"
            description="Sayım aktif ürünlerle yapılır; önce ürün ekleyin."
          />
        </section>
      ) : (
        <div className={styles.countLayout}>
          <section className={styles.tableCard} aria-label="Sayım">
            <table className={styles.countTable}>
              <thead>
                <tr>
                  <th scope="col">Ürün</th>
                  <th scope="col" className={styles.num}>
                    Sistemde
                  </th>
                  <th scope="col" className={styles.num}>
                    Sayılan
                  </th>
                  <th scope="col" className={styles.num}>
                    Fark
                  </th>
                </tr>
              </thead>
              <tbody>
                {products.map((p) => {
                  const text = counted[p.id]?.trim() ?? '';
                  const value = /^\d+$/.test(text) ? Number(text) : null;
                  const delta = value === null ? null : value - p.stockQuantity;
                  return (
                    <tr key={p.id}>
                      <td>
                        <span className={styles.nameCell}>
                          <strong>{p.name}</strong>
                          {p.manufacturer ? (
                            <span className={styles.muted}>{p.manufacturer}</span>
                          ) : null}
                        </span>
                      </td>
                      <td className={styles.num}>{units(p.stockQuantity)}</td>
                      <td className={styles.num}>
                        <input
                          className={styles.countInput}
                          inputMode="numeric"
                          aria-label={`${p.name} sayılan adet`}
                          placeholder="—"
                          value={counted[p.id] ?? ''}
                          onChange={(event) => {
                            setCounted((current) => ({ ...current, [p.id]: event.target.value }));
                          }}
                        />
                      </td>
                      <td className={styles.num}>
                        {delta === null ? (
                          <span className={styles.muted}>sayılmadı</span>
                        ) : delta === 0 ? (
                          '—'
                        ) : (
                          <strong className={delta > 0 ? styles.plus : styles.minus}>
                            {signed(delta)}
                          </strong>
                        )}
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
            <p className={styles.tableNote}>
              Boş bıraktığınız satır sayılmamış sayılır ve değişmez.
            </p>
          </section>
          <aside className={styles.card} aria-labelledby="sayim-ozeti">
            <h2 id="sayim-ozeti" className={styles.sectionTitle}>
              Sayım özeti
            </h2>
            <p className={styles.hint}>
              Raftaki adedi girin; fark olan ürünlere sayım düzeltmesi yazılır.
            </p>
            <dl className={styles.summary}>
              <div className={styles.summaryLine}>
                <dt>Sayılan ürün</dt>
                <dd>{`${formatCount(lines.length)} / ${formatCount(products.length)}`}</dd>
              </div>
              <div className={styles.summaryLine}>
                <dt>Düzeltilecek</dt>
                <dd>{`${formatCount(deltas.filter((d) => d !== 0).length)} ürün`}</dd>
              </div>
              <div className={styles.summaryLine}>
                <dt>Eksik</dt>
                <dd className={missing < 0 ? styles.minus : undefined}>
                  {missing < 0 ? `${signed(missing)} adet` : '—'}
                </dd>
              </div>
              <div className={styles.summaryLine}>
                <dt>Fazla</dt>
                <dd className={extra > 0 ? styles.plus : undefined}>
                  {extra > 0 ? `${signed(extra)} adet` : '—'}
                </dd>
              </div>
              <div className={styles.summaryLine}>
                <dt>Son sayım</dt>
                <dd>
                  {summary?.lastCountedUtc
                    ? [
                        formatDate(
                          toBranchDate(new Date(summary.lastCountedUtc), defaultTimeZone),
                          'dayMonth',
                        ),
                        summary.lastCountedByName,
                      ]
                        .filter(Boolean)
                        .join(' · ')
                    : '—'}
                </dd>
              </div>
            </dl>
          </aside>
        </div>
      )}
    </Page>
  );
}

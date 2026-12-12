import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatDate, formatMoney } from '@omvila/ui-web/format';
import { Badge, Banner, Button, Drawer, Skeleton, useToast } from '@omvila/ui-web/panel';
import { toBranchDate } from '@omvila/ui-web/time';
import { useQuery } from '@tanstack/react-query';
import { Minus, Plus } from 'lucide-react';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import { defaultTimeZone } from '@/app/config';
import { useSession } from '@/app/session';
import { productQuery, useUpdateProduct } from './api';
import type { ProductDetail, StockMovementKind } from './api';
import { movementTitle, signed, stockBadge, units } from './labels';
import { ProductFormModal } from './ProductFormModal';
import styles from './Products.module.css';
import { StockMovementModal } from './StockMovementModal';

/**
 * Ürün yan paneli (salon-paneli/UrunDetay): şube stoğu ve durumu, "Stok girişi" / "Stoktan düş" (stock.manage), fiyat,
 * satış primi, bu ay satılan, şubedeki son hareketler; altta "Düzenle" ve "Arşivle" / "Arşivden çıkar" (product.manage).
 */
export function ProductDrawer({
  productId,
  branchId,
  branchName,
  onClose,
}: {
  productId: string;
  branchId: string;
  branchName: string;
  onClose: () => void;
}) {
  const api = useApi();
  const { can } = useSession();
  const toast = useToast();
  const query = useQuery(productQuery(api, productId, branchId));
  const update = useUpdateProduct();
  const [editing, setEditing] = useState(false);
  const [moving, setMoving] = useState<StockMovementKind | null>(null);
  const [problem, setProblem] = useState<string | null>(null);
  const product = query.data;

  if (!product) {
    return (
      <Drawer open onClose={onClose} title="Ürün" titleStyle="context">
        {query.isError ? (
          <Banner
            tone="hata"
            title={errorMessage(query.error instanceof ApiProblem ? query.error.code : undefined)}
            action={
              <Button size="sm" onClick={() => void query.refetch()}>
                Tekrar dene
              </Button>
            }
          />
        ) : (
          <Skeleton variant="block" height="240px" />
        )}
      </Drawer>
    );
  }

  const toggleArchive = () => {
    setProblem(null);
    update.mutate(
      { product, branchId, body: { isActive: !product.isActive } },
      {
        onSuccess: () => {
          toast.show({ title: product.isActive ? 'Ürün arşivlendi' : 'Ürün arşivden çıkarıldı' });
          if (product.isActive) {
            onClose();
          }
        },
        onError: (failure) => {
          setProblem(
            failure instanceof ApiProblem && failure.code === 'validation_failed'
              ? 'Bu adda veya barkodla aktif bir ürün var; önce onu düzenleyin.'
              : errorMessage(failure instanceof ApiProblem ? failure.code : undefined),
          );
        },
      },
    );
  };

  const context = [
    'Ürün',
    product.manufacturer,
    product.barcode ? `barkod ${product.barcode}` : null,
  ]
    .filter(Boolean)
    .join(' · ');
  return (
    <>
      <Drawer
        open={!editing && moving === null}
        onClose={onClose}
        title={context}
        titleStyle="context"
        footer={
          can('product.manage') ? (
            <div className={styles.drawerFoot}>
              <Button
                onClick={() => {
                  setEditing(true);
                }}
              >
                Düzenle
              </Button>
              <Button variant="ghost" loading={update.isPending} onClick={toggleArchive}>
                {product.isActive ? 'Arşivle' : 'Arşivden çıkar'}
              </Button>
            </div>
          ) : undefined
        }
      >
        <ProductBody
          product={product}
          branchName={branchName}
          problem={problem}
          onMove={can('stock.manage') && product.isActive ? setMoving : undefined}
        />
      </Drawer>
      {editing ? (
        <ProductFormModal
          branchId={branchId}
          branchName={branchName}
          product={product}
          onClose={() => {
            setEditing(false);
          }}
        />
      ) : null}
      {moving ? (
        <StockMovementModal
          product={product}
          branchId={branchId}
          branchName={branchName}
          initialKind={moving}
          onClose={() => {
            setMoving(null);
          }}
        />
      ) : null}
    </>
  );
}

function ProductBody({
  product,
  branchName,
  problem,
  onMove,
}: {
  product: ProductDetail;
  branchName: string;
  problem: string | null;
  onMove: ((kind: StockMovementKind) => void) | undefined;
}) {
  const badge = stockBadge(product.stockStatus);
  const soldAmount = {
    amountMinor: product.price.amountMinor * product.soldThisMonthQuantity,
    currency: product.price.currency,
  };
  return (
    <div className={styles.detail}>
      <h2 className={styles.drawerTitle}>{product.name}</h2>
      {problem ? <Banner tone="hata" title={problem} /> : null}
      <section className={styles[`stockCard${product.stockStatus}`]} aria-label="Stok">
        <div className={styles.stockHead}>
          <span className={styles.stockLabel}>{`Stok · ${branchName}`}</span>
          <Badge tone={badge.tone}>{product.isActive ? badge.label : 'Arşivde'}</Badge>
        </div>
        <strong className={styles.stockValue}>{units(product.stockQuantity)}</strong>
        <span
          className={styles.stockSub}
        >{`azalma eşiği ${String(product.lowStockThreshold)}`}</span>
      </section>
      {onMove ? (
        <div className={styles.moveButtons}>
          <Button
            size="sm"
            icon={<Plus size={16} aria-hidden="true" />}
            onClick={() => {
              onMove('Received');
            }}
          >
            Stok girişi
          </Button>
          <Button
            size="sm"
            icon={<Minus size={16} aria-hidden="true" />}
            onClick={() => {
              onMove('Consumed');
            }}
          >
            Stoktan düş
          </Button>
        </div>
      ) : null}
      <dl className={styles.summary}>
        <div className={styles.summaryLine}>
          <dt>Satış fiyatı</dt>
          <dd>{formatMoney(product.price)}</dd>
        </div>
        <div className={styles.summaryLine}>
          <dt>Satış primi</dt>
          <dd>
            {product.saleCommissionPercent == null
              ? 'Personel oranı'
              : `%${String(product.saleCommissionPercent)}`}
          </dd>
        </div>
        <div className={styles.summaryLine}>
          <dt>Bu ay satılan</dt>
          <dd>
            {product.soldThisMonthQuantity > 0
              ? `${units(product.soldThisMonthQuantity)} · ${formatMoney(soldAmount)}`
              : '—'}
          </dd>
        </div>
      </dl>
      <section aria-labelledby="urun-hareketler">
        <h3 id="urun-hareketler" className={styles.sectionTitle}>
          {`Son hareketler · ${branchName}`}
        </h3>
        {product.movements.length === 0 ? (
          <p className={styles.hint}>Bu şubede henüz hareket yok.</p>
        ) : (
          <ul className={styles.movements}>
            {product.movements.map((m) => (
              <li key={m.id} className={styles.movement}>
                <span className={styles.movementText}>
                  <strong>{movementTitle(m)}</strong>
                  <span className={styles.muted}>
                    {[
                      m.byName,
                      formatDate(
                        toBranchDate(new Date(m.occurredUtc), defaultTimeZone),
                        'dayMonth',
                      ),
                    ]
                      .filter(Boolean)
                      .join(' · ')}
                  </span>
                </span>
                <strong className={m.delta > 0 ? styles.plus : styles.minus}>
                  {signed(m.delta)}
                </strong>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  );
}

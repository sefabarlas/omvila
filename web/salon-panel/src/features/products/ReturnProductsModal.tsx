import { ApiProblem } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatMoney, formatTime } from '@omvila/ui-web/format';
import {
  Avatar,
  Banner,
  Button,
  Checkbox,
  IconButton,
  Modal,
  Skeleton,
  Switch,
  TextField,
  useToast,
} from '@omvila/ui-web/panel';
import { useQueries, useQuery } from '@tanstack/react-query';
import { Minus, Plus } from 'lucide-react';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import { defaultTimeZone } from '@/app/config';
import { useSession } from '@/app/session';
import { firstName, methodLabels } from '@/features/checkout/checkout';
import { productQuery, productSaleQuery, useReturnProducts } from './api';
import type { ProductSaleDetail } from './api';
import { units } from './labels';
import styles from './Products.module.css';

type Picked = Record<string, number>;

/** İade edilebilir adet: satılan − önceden iade edilen. */
function returnable(line: ProductSaleDetail['lines'][number]): number {
  return line.quantity - line.returnedQuantity;
}

/**
 * "Ürün iadesi" (salon-paneli/UrunIade; payment.collect): Kasa'da ürün satırına tıklayınca açılır. Satılan ürünler
 * (adet seçilir), "Stoka geri ekle" (varsayılan açık; açılmış veya hasarlı üründe kapatılır), iade nedeni (zorunlu).
 * Parayı salon geri verir; OMVILA tahsilatı iade olarak işaretler, ürün primi geri alınır. Hizmet ödemesi değişmez.
 */
export function ReturnProductsModal({
  productSaleId,
  dayLabel,
  onClose,
}: {
  productSaleId: string;
  /** Satış gününün etiketi ("bugün"). */
  dayLabel: string;
  onClose: () => void;
}) {
  const api = useApi();
  const query = useQuery(productSaleQuery(api, productSaleId));
  const sale = query.data;
  if (sale) {
    return <ReturnForm sale={sale} dayLabel={dayLabel} onClose={onClose} />;
  }

  return (
    <Modal open onClose={onClose} title="Ürün iadesi" size="ml">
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
    </Modal>
  );
}

function ReturnForm({
  sale,
  dayLabel,
  onClose,
}: {
  sale: ProductSaleDetail;
  dayLabel: string;
  onClose: () => void;
}) {
  const api = useApi();
  const toast = useToast();
  const { session } = useSession();
  const save = useReturnProducts();
  const open = sale.lines.filter((l) => returnable(l) > 0);
  const [picked, setPicked] = useState<Picked>(() =>
    open.length === 1 && open[0] ? { [open[0].id]: returnable(open[0]) } : {},
  );
  const [restock, setRestock] = useState(true);
  const [reason, setReason] = useState('');
  const [showErrors, setShowErrors] = useState(false);
  const [problem, setProblem] = useState<string | null>(null);
  const chosen = open.filter((l) => (picked[l.id] ?? 0) > 0);
  const amountMinor = chosen.reduce(
    (sum, l) => sum + l.unitPrice.amountMinor * (picked[l.id] ?? 0),
    0,
  );
  const methods = [...new Set(sale.payments.map((p) => p.method))];
  const method = methods.length === 1 && methods[0] ? methodLabels[methods[0]] : null;
  const branchName = session.branches.find((b) => b.id === sale.branchId)?.name ?? '';
  const stocks = useQueries({
    queries: chosen.map((l) => ({
      ...productQuery(api, l.productId, sale.branchId),
      enabled: restock,
    })),
  });

  const submit = () => {
    setShowErrors(true);
    setProblem(null);
    if (chosen.length === 0 || reason.trim() === '') {
      return;
    }

    save.mutate(
      {
        sale,
        body: {
          lines: chosen.map((l) => ({ lineId: l.id, quantity: picked[l.id] ?? 0 })),
          restock,
          reason: reason.trim(),
        },
      },
      {
        onSuccess: () => {
          toast.show({
            tone: 'basari',
            title: 'İade kaydedildi',
            message: `${formatMoney({ amountMinor, currency: sale.total.currency })} iade olarak işaretlendi.`,
          });
          onClose();
        },
        onError: (failure) => {
          setProblem(
            failure instanceof ApiProblem && failure.status === 412
              ? 'Satış bu arada değişti. Pencereyi kapatıp yeniden açın.'
              : errorMessage(failure instanceof ApiProblem ? failure.code : undefined),
          );
        },
      },
    );
  };

  const money = (minor: number) =>
    formatMoney({ amountMinor: minor, currency: sale.total.currency });
  return (
    <Modal
      open
      onClose={onClose}
      title="Ürün iadesi"
      size="ml"
      footer={
        <>
          <Button onClick={onClose}>{open.length === 0 ? 'Kapat' : 'Vazgeç'}</Button>
          {open.length === 0 ? null : (
            <Button
              variant="primary"
              loading={save.isPending}
              loadingLabel="Kaydediliyor…"
              onClick={submit}
            >
              {amountMinor > 0 ? `${money(amountMinor)} iadeyi kaydet` : 'İadeyi kaydet'}
            </Button>
          )}
        </>
      }
    >
      <div className={styles.form}>
        {problem ? <Banner tone="hata" title={problem} /> : null}
        <p className={styles.saleStrip}>
          {sale.customer ? <Avatar name={sale.customer.fullName} size="sm" /> : null}
          <span>
            <strong>{sale.customer?.fullName ?? 'Müşterisiz satış'}</strong>
            {[
              '',
              `${dayLabel} ${formatTime(sale.soldUtc, defaultTimeZone)}`,
              method,
              sale.sellerName ? `satan ${firstName(sale.sellerName) ?? ''}` : null,
            ]
              .filter((part) => part !== null)
              .join(' · ')}
          </span>
        </p>
        {open.length === 0 ? (
          <Banner tone="bilgi" title="Bu satışın bütün ürünleri iade edildi" />
        ) : (
          <>
            <section aria-labelledby="iade-urunler">
              <h3 id="iade-urunler" className={styles.sectionTitle}>
                İade edilecek ürünler
              </h3>
              <ul className={styles.returnLines}>
                {open.map((line) => {
                  const max = returnable(line);
                  const count = picked[line.id] ?? 0;
                  return (
                    <li key={line.id} className={styles.returnLine}>
                      <Checkbox
                        label={<strong>{line.name}</strong>}
                        description={`${String(line.quantity)} adet satıldı · ${formatMoney(line.unitPrice)}${line.returnedQuantity > 0 ? ` · ${String(line.returnedQuantity)} iade edildi` : ''}`}
                        checked={count > 0}
                        onChange={(event) => {
                          setPicked({ ...picked, [line.id]: event.target.checked ? max : 0 });
                        }}
                      />
                      <span className={styles.stepper}>
                        <IconButton
                          size="sm"
                          variant="secondary"
                          label={`${line.name} iade adedini azalt`}
                          icon={<Minus size={16} />}
                          disabled={count <= 1}
                          onClick={() => {
                            setPicked({ ...picked, [line.id]: count - 1 });
                          }}
                        />
                        <span className={styles.quantity}>{count}</span>
                        <IconButton
                          size="sm"
                          variant="secondary"
                          label={`${line.name} iade adedini artır`}
                          icon={<Plus size={16} />}
                          disabled={count >= max}
                          onClick={() => {
                            setPicked({ ...picked, [line.id]: count + 1 });
                          }}
                        />
                      </span>
                      <strong className={styles.amount}>
                        {money(line.unitPrice.amountMinor * Math.max(count, 0))}
                      </strong>
                    </li>
                  );
                })}
              </ul>
              {showErrors && chosen.length === 0 ? (
                <p className={styles.error} role="alert">
                  İade edilecek ürünü seçin.
                </p>
              ) : null}
            </section>
            <Switch
              label="Stoka geri ekle"
              description="Açılmış veya hasarlı üründe kapatın; stok değişmez."
              checked={restock}
              onChange={(event) => {
                setRestock(event.target.checked);
              }}
            />
            <TextField
              label="İade nedeni"
              autoComplete="off"
              maxLength={300}
              placeholder="Saçına uymadı"
              value={reason}
              error={showErrors && reason.trim() === '' ? 'İade nedenini yazın.' : undefined}
              onChange={(event) => {
                setReason(event.target.value);
              }}
            />
            <dl className={styles.summary}>
              {restock
                ? chosen.map((line, i) => {
                    const stock = stocks[i]?.data?.stockQuantity;
                    return stock === undefined ? null : (
                      <div key={line.id} className={styles.summaryLine}>
                        <dt>
                          {chosen.length > 1
                            ? `${line.name} · ${branchName} stoku`
                            : `${branchName} stoku`}
                        </dt>
                        <dd>{`${String(stock)} → ${units(stock + (picked[line.id] ?? 0))}`}</dd>
                      </div>
                    );
                  })
                : null}
              <div className={styles.summaryLine}>
                <dt>
                  <strong>İade tutarı</strong>
                </dt>
                <dd>{method ? `${money(amountMinor)} · ${method}` : money(amountMinor)}</dd>
              </div>
            </dl>
            <p className={styles.hint}>
              Parayı müşteriye salonunuz geri verir; OMVILA tahsilatı iade olarak işaretler. Ürün
              primi geri alınır. Hizmet ödemesi bu pencereden değişmez.
            </p>
          </>
        )}
      </div>
    </Modal>
  );
}

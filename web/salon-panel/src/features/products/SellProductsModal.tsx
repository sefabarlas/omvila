import { ApiProblem, idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { formatMoney, moneyInputValue } from '@omvila/ui-web/format';
import { Banner, Button, Modal, Select, TextField, useToast } from '@omvila/ui-web/panel';
import { branchToday } from '@omvila/ui-web/time';
import { useQuery } from '@tanstack/react-query';
import { Plus, X } from 'lucide-react';
import { useState } from 'react';
import { useApi } from '@/app/api-context';
import { useClock } from '@/app/clock';
import { defaultTimeZone } from '@/app/config';
import { CustomerPicker } from '@/features/appointments/CustomerPicker';
import type { CustomerChoice } from '@/features/appointments/CustomerPicker';
import {
  checkRows,
  maxPaymentRows,
  methodLabels,
  remainderFor,
} from '@/features/checkout/checkout';
import type { CollectedMethod, PaymentRow } from '@/features/checkout/checkout';
import { staffQuery } from '@/features/services/api';
import { Segmented } from '@/shared/Segmented';
import { useSellProducts } from './api';
import { linesTotalMinor, ProductLines } from './ProductLines';
import type { ProductLine } from './ProductLines';
import styles from './Products.module.css';

const methods: readonly { value: CollectedMethod; label: string }[] = (
  ['Cash', 'Card', 'Transfer'] as const
).map((value) => ({ value, label: methodLabels[value] }));
const ordinal = ['İkinci', 'Üçüncü'];

/**
 * "Ürün sat" (salon-paneli/UrunSat; payment.collect): randevusuz satış. Müşteri ve satan personel isteğe bağlı; ürünler
 * ad veya barkodla eklenir; ödeme yöntemi ve "İkinci ödeme ekle" (en çok üç satır, toplam satış tutarına eşit). Satış
 * bugünkü kasaya tahsilat olarak yazılır ve stoktan düşer; hediye çeki ürün ödemesinde kullanılmaz. Kart, salonun kendi
 * POS'udur (OMVILA ödeme almaz). Pencere başına bir Idempotency-Key; sunucu reddederse yenilenir.
 */
export function SellProductsModal({
  branchId,
  onClose,
}: {
  branchId: string;
  onClose: () => void;
}) {
  const api = useApi();
  const clock = useClock();
  const toast = useToast();
  const staff = useQuery(staffQuery(api));
  const sell = useSellProducts();
  const [key, setKey] = useState(() => idempotencyKey()['Idempotency-Key']);
  const [choice, setChoice] = useState<CustomerChoice>({ kind: 'search' });
  const [lines, setLines] = useState<ProductLine[]>([]);
  const [sellerId, setSellerId] = useState('');
  const [rows, setRows] = useState<PaymentRow[]>([{ method: 'Cash', amount: '' }]);
  const [rowErrors, setRowErrors] = useState<(string | undefined)[]>([]);
  const [totalError, setTotalError] = useState<string | undefined>();
  const [linesError, setLinesError] = useState<string | undefined>();
  const [sellerError, setSellerError] = useState<string | undefined>();
  const [problem, setProblem] = useState<string | null>(null);
  const today = branchToday(clock, defaultTimeZone);
  const total = linesTotalMinor(lines);
  const sellers = (staff.data?.items ?? []).filter(
    (s) => s.isActive && (s.branchIds.length === 0 || s.branchIds.includes(branchId)),
  );
  // Tek ödeme satırında tutar satış toplamını izler; satır eklenince kullanıcı böler.
  const shownRows =
    rows.length === 1 && rows[0]
      ? [{ ...rows[0], amount: total > 0 ? moneyInputValue(total) : '' }]
      : rows;

  const resetErrors = () => {
    setRowErrors([]);
    setTotalError(undefined);
    setLinesError(undefined);
    setProblem(null);
  };

  const updateRow = (index: number, patch: Partial<PaymentRow>) => {
    resetErrors();
    setRows(shownRows.map((row, i) => (i === index ? { ...row, ...patch } : row)));
  };

  const submit = () => {
    resetErrors();
    if (lines.length === 0) {
      setLinesError('En az bir ürün ekleyin.');
      return;
    }

    const check = checkRows(shownRows, total);
    if (!check.ok) {
      setRowErrors(check.rowErrors);
      setTotalError(check.totalError);
      return;
    }

    sell.mutate(
      {
        key,
        body: {
          branchId,
          customerId: choice.kind === 'existing' ? choice.customer.id : null,
          sellerStaffId: sellerId === '' ? null : sellerId,
          lines: lines.map((l) => ({ productId: l.product.id, quantity: l.quantity })),
          payments: check.amounts.map((amountMinor, i) => ({
            method: (shownRows[i]?.method ?? 'Cash') as CollectedMethod,
            amount: { amountMinor, currency: 'TRY' as const },
          })),
        },
      },
      {
        onSuccess: (sale) => {
          toast.show({
            tone: 'basari',
            title: 'Satış kaydedildi',
            message: `${formatMoney(sale.total)} kasaya işlendi.`,
          });
          onClose();
        },
        onError: (failure) => {
          if (failure instanceof ApiProblem) {
            setKey(idempotencyKey()['Idempotency-Key']);
          }

          if (failure instanceof ApiProblem && failure.errors.sellerStaffId) {
            setSellerError('Bu personel bu şubede çalışmıyor. Başka personel seçin.');
            return;
          }

          if (failure instanceof ApiProblem && failure.code === 'invalid_state_transition') {
            setLinesError('Satırlardan biri arşivlenmiş. Kaldırıp yeniden ekleyin.');
            return;
          }

          setProblem(errorMessage(failure instanceof ApiProblem ? failure.code : undefined));
        },
      },
    );
  };

  return (
    <Modal
      open
      onClose={onClose}
      title="Ürün sat"
      size="lg"
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            loading={sell.isPending}
            loadingLabel="Kaydediliyor…"
            onClick={submit}
          >
            {total > 0
              ? `${formatMoney({ amountMinor: total, currency: 'TRY' })} al ve satışı kaydet`
              : 'Satışı kaydet'}
          </Button>
        </>
      }
    >
      <div className={styles.form}>
        {problem ? <Banner tone="hata" title={problem} /> : null}
        <CustomerPicker
          value={choice}
          onChange={setChoice}
          today={today}
          allowNew={false}
          label="Müşteri (isteğe bağlı)"
        />
        <section aria-labelledby="urun-sat-urunler">
          <h3 id="urun-sat-urunler" className={styles.sectionTitle}>
            Ürünler
          </h3>
          <ProductLines
            branchId={branchId}
            lines={lines}
            onChange={(next) => {
              resetErrors();
              setLines(next);
            }}
          />
          {linesError ? (
            <p className={styles.error} role="alert">
              {linesError}
            </p>
          ) : null}
        </section>
        <div className={styles.sellerTotal}>
          <Select
            label="Satan personel (isteğe bağlı)"
            value={sellerId}
            error={sellerError}
            options={[
              { value: '', label: 'Seçilmedi' },
              ...sellers.map((s) => ({ value: s.id, label: s.displayName ?? s.fullName })),
            ]}
            onChange={(event) => {
              setSellerError(undefined);
              setSellerId(event.target.value);
            }}
          />
          <div className={styles.totalLine}>
            <span>Toplam</span>
            <strong>{formatMoney({ amountMinor: total, currency: 'TRY' })}</strong>
          </div>
        </div>
        {shownRows.map((row, index) => {
          const title = index === 0 ? 'Ödeme yöntemi' : `${ordinal[index - 1] ?? ''} ödeme`;
          const last = index === shownRows.length - 1;
          return (
            <section key={index} className={styles.payment} aria-label={title}>
              <h3 className={styles.sectionTitle}>{title}</h3>
              <div className={styles.paymentRow}>
                <Segmented<CollectedMethod>
                  legend={title}
                  name={`urun-odeme-${String(index)}`}
                  options={methods}
                  value={row.method as CollectedMethod}
                  onChange={(method) => {
                    updateRow(index, { method });
                  }}
                />
                {shownRows.length > 1 ? (
                  <TextField
                    className={styles.amountField}
                    label="Tutar"
                    hideLabel
                    inputMode="decimal"
                    suffix="₺"
                    value={row.amount}
                    error={rowErrors[index]}
                    onChange={(event) => {
                      updateRow(index, { amount: event.target.value });
                    }}
                  />
                ) : null}
                {index > 0 ? (
                  <Button
                    variant="ghost"
                    size="sm"
                    icon={<X size={16} aria-hidden="true" />}
                    onClick={() => {
                      resetErrors();
                      setRows(shownRows.filter((_, i) => i !== index));
                    }}
                  >
                    Kaldır
                  </Button>
                ) : null}
                {last && shownRows.length < maxPaymentRows && total > 0 ? (
                  <Button
                    variant="ghost"
                    size="sm"
                    icon={<Plus size={16} aria-hidden="true" />}
                    onClick={() => {
                      resetErrors();
                      const first = shownRows.map((r) => ({ ...r }));
                      setRows([...first, { method: 'Card', amount: remainderFor(first, total) }]);
                    }}
                  >
                    {`${ordinal[shownRows.length - 1] ?? ''} ödeme ekle`}
                  </Button>
                ) : null}
              </div>
            </section>
          );
        })}
        {totalError ? (
          <p className={styles.error} role="alert">
            {totalError}
          </p>
        ) : null}
        <p className={styles.hint}>
          Satış bugünkü kasaya tahsilat olarak yazılır ve stoktan düşer. Satış primi satan personele
          yazılır. Hediye çeki ürün ödemesinde kullanılmaz.
        </p>
      </div>
    </Modal>
  );
}

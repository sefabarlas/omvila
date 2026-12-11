import { ApiProblem, idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage } from '@omvila/ui-web/errors';
import { Banner, Button, Modal, Select, TextField } from '@omvila/ui-web/panel';
import { Package } from 'lucide-react';
import { useState } from 'react';
import { Segmented } from '@/shared/Segmented';
import { useRecordStockMovement } from './api';
import type { ProductDetail, StockMovementKind } from './api';
import { maxMovementQuantity, units } from './labels';
import styles from './Products.module.css';

type Direction = 'in' | 'out';

const directions: readonly { value: Direction; label: string }[] = [
  { value: 'in', label: 'Stok girişi' },
  { value: 'out', label: 'Stoktan düş' },
];

const outReasons: readonly { value: StockMovementKind; label: string }[] = [
  { value: 'Consumed', label: 'Salonda kullanıldı' },
  { value: 'Damaged', label: 'Fire' },
];

/**
 * Stok hareketi (salon-paneli/StokHareketi; stock.manage): giriş veya çıkış (neden: Salonda kullanıldı, Fire), adet
 * 1–9.999, isteğe bağlı not; stok önizlemesi "2 → 14 adet". Satış ve iade stoka kendiliğinden yazılır.
 */
export function StockMovementModal({
  product,
  branchId,
  branchName,
  initialKind,
  onClose,
}: {
  product: ProductDetail;
  branchId: string;
  branchName: string;
  initialKind: StockMovementKind;
  onClose: () => void;
}) {
  const record = useRecordStockMovement();
  const [key] = useState(() => idempotencyKey()['Idempotency-Key']);
  const [direction, setDirection] = useState<Direction>(initialKind === 'Received' ? 'in' : 'out');
  const [reason, setReason] = useState<StockMovementKind>(
    initialKind === 'Received' ? 'Consumed' : initialKind,
  );
  const [quantity, setQuantity] = useState('');
  const [note, setNote] = useState('');
  const [showErrors, setShowErrors] = useState(false);
  const [problem, setProblem] = useState<string | null>(null);
  const value = /^\d+$/.test(quantity.trim()) ? Number(quantity.trim()) : null;
  const invalid = value === null || value < 1 || value > maxMovementQuantity;
  const after = product.stockQuantity + (invalid ? 0 : direction === 'in' ? value : -value);

  const submit = () => {
    setShowErrors(true);
    setProblem(null);
    if (invalid) {
      return;
    }

    record.mutate(
      {
        key,
        productId: product.id,
        body: {
          branchId,
          kind: direction === 'in' ? 'Received' : reason,
          quantity: value,
          note: note.trim() === '' ? null : note.trim(),
        },
      },
      {
        onSuccess: onClose,
        onError: (failure) => {
          setProblem(errorMessage(failure instanceof ApiProblem ? failure.code : undefined));
        },
      },
    );
  };

  return (
    <Modal
      open
      onClose={onClose}
      title="Stok hareketi"
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            loading={record.isPending}
            loadingLabel="Kaydediliyor…"
            onClick={submit}
          >
            {direction === 'in' ? 'Girişi kaydet' : 'Çıkışı kaydet'}
          </Button>
        </>
      }
    >
      <div className={styles.form}>
        {problem ? <Banner tone="hata" title={problem} /> : null}
        <p className={styles.branchStrip}>
          <Package size={16} aria-hidden="true" />
          <span>
            <strong>{product.name}</strong>
            {` · ${branchName} stoku ${units(product.stockQuantity)}`}
          </span>
        </p>
        <Segmented<Direction>
          legend="Hareket"
          name="stok-hareketi"
          options={directions}
          value={direction}
          onChange={setDirection}
        />
        <div className={styles.row}>
          <TextField
            label="Adet"
            inputMode="numeric"
            autoComplete="off"
            suffix="adet"
            value={quantity}
            error={
              showErrors && invalid
                ? `Adet 1 ile ${String(maxMovementQuantity)} arasında olmalı.`
                : undefined
            }
            onChange={(event) => {
              setQuantity(event.target.value);
            }}
          />
          {direction === 'out' ? (
            <Select
              label="Neden"
              value={reason}
              options={outReasons}
              onChange={(event) => {
                setReason(event.target.value as StockMovementKind);
              }}
            />
          ) : (
            <TextField
              label="Not (isteğe bağlı)"
              autoComplete="off"
              maxLength={200}
              placeholder="Tedarikçi teslimatı"
              value={note}
              onChange={(event) => {
                setNote(event.target.value);
              }}
            />
          )}
        </div>
        <div className={styles.summaryLine}>
          <span>{`${branchName} stoku`}</span>
          <strong>{`${String(product.stockQuantity)} → ${units(after)}`}</strong>
        </div>
        <p className={styles.hint}>
          Stoktan düşerken neden seçilir: Salonda kullanıldı veya Fire. Satış ve iade stoka
          kendiliğinden yazılır.
        </p>
      </div>
    </Modal>
  );
}

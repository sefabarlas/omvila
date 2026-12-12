import { ApiProblem, idempotencyKey } from '@omvila/api-client-ts';
import { errorMessage, serverFieldErrors } from '@omvila/ui-web/errors';
import { moneyInputValue, parseMoneyInput } from '@omvila/ui-web/format';
import { Banner, Button, Modal, TextField } from '@omvila/ui-web/panel';
import { useState } from 'react';
import { useCreateProduct, useUpdateProduct } from './api';
import type { ProductDetail } from './api';
import { defaultLowStockThreshold, maxMovementQuantity } from './labels';
import styles from './Products.module.css';

type Field = 'name' | 'manufacturer' | 'barcode' | 'price' | 'percent' | 'threshold' | 'initial';

const pathToField: Record<string, Field> = {
  name: 'name',
  manufacturer: 'manufacturer',
  barcode: 'barcode',
  price: 'price',
  'price.amountMinor': 'price',
  saleCommissionPercent: 'percent',
  lowStockThreshold: 'threshold',
  'initialStock.quantity': 'initial',
};

function wholeNumber(text: string): number | null {
  return /^\d+$/.test(text.trim()) ? Number(text.trim()) : null;
}

/**
 * "Ürün ekle" (salon-paneli/UrunEkle) ve yan paneldeki "Düzenle": ad, ürün markası, barkod, satış fiyatı, satış primi
 * (boşsa personel oranı), azalma eşiği; eklerken seçili şubenin başlangıç stoku. Fiyat bütün şubelerde aynıdır.
 * Ad ve barkod marka içinde benzersizdir (400 already_exists alanın altında).
 */
export function ProductFormModal({
  branchId,
  branchName,
  product,
  onClose,
}: {
  branchId: string;
  branchName: string;
  product?: ProductDetail;
  onClose: () => void;
}) {
  const create = useCreateProduct();
  const update = useUpdateProduct();
  const [key] = useState(() => idempotencyKey()['Idempotency-Key']);
  const [name, setName] = useState(product?.name ?? '');
  const [manufacturer, setManufacturer] = useState(product?.manufacturer ?? '');
  const [barcode, setBarcode] = useState(product?.barcode ?? '');
  const [price, setPrice] = useState(product ? moneyInputValue(product.price.amountMinor) : '');
  const [percent, setPercent] = useState(
    product?.saleCommissionPercent == null ? '' : String(product.saleCommissionPercent),
  );
  const [threshold, setThreshold] = useState(
    String(product?.lowStockThreshold ?? defaultLowStockThreshold),
  );
  const [initial, setInitial] = useState('');
  const [showErrors, setShowErrors] = useState(false);
  const [server, setServer] = useState<Partial<Record<Field, string>>>({});
  const [problem, setProblem] = useState<string | null>(null);

  const priceMinor = parseMoneyInput(price);
  const percentValue = percent.trim() === '' ? null : Number(percent.replace(',', '.'));
  const thresholdValue = wholeNumber(threshold);
  const initialValue = initial.trim() === '' ? 0 : wholeNumber(initial);
  const local: Partial<Record<Field, string>> = {
    ...(name.trim() === '' ? { name: 'Ürün adını yazın.' } : {}),
    ...(priceMinor === null || priceMinor <= 0 ? { price: 'Fiyatı yazın: 420' } : {}),
    ...(percentValue !== null &&
    (Number.isNaN(percentValue) || percentValue < 0 || percentValue > 100)
      ? { percent: 'Oran 0 ile 100 arasında olmalı.' }
      : {}),
    ...(thresholdValue === null ? { threshold: 'Eşiği tam sayı yazın: 3' } : {}),
    ...(initialValue === null || initialValue > maxMovementQuantity
      ? { initial: `Adet 0 ile ${String(maxMovementQuantity)} arasında olmalı.` }
      : {}),
  };
  const error = (field: Field) => (showErrors ? (local[field] ?? server[field]) : server[field]);

  const fail = (failure: unknown) => {
    const mapped = serverFieldErrors<Field>(
      failure,
      (path) => pathToField[path],
      (field, code) =>
        code === 'already_exists'
          ? field === 'barcode'
            ? 'Bu barkodla bir ürün zaten var.'
            : 'Bu adda bir ürün zaten var.'
          : undefined,
    );
    setServer(mapped.fields);
    if (Object.keys(mapped.fields).length === 0 || mapped.unmapped > 0) {
      setProblem(errorMessage(failure instanceof ApiProblem ? failure.code : undefined));
    }
  };

  const submit = () => {
    setShowErrors(true);
    setServer({});
    setProblem(null);
    if (Object.keys(local).length > 0 || priceMinor === null || thresholdValue === null) {
      return;
    }

    const fields = {
      name: name.trim(),
      manufacturer: manufacturer.trim() === '' ? null : manufacturer.trim(),
      barcode: barcode.trim() === '' ? null : barcode.trim(),
      price: { amountMinor: priceMinor, currency: 'TRY' as const },
      saleCommissionPercent: percentValue,
      lowStockThreshold: thresholdValue,
    };
    if (product) {
      update.mutate({ product, branchId, body: fields }, { onSuccess: onClose, onError: fail });
      return;
    }

    create.mutate(
      {
        key,
        body: {
          ...fields,
          initialStock: initialValue ? { branchId, quantity: initialValue } : null,
        },
      },
      { onSuccess: onClose, onError: fail },
    );
  };

  return (
    <Modal
      open
      onClose={onClose}
      title={product ? 'Ürünü düzenle' : 'Ürün ekle'}
      size="ml"
      footer={
        <>
          <Button onClick={onClose}>Vazgeç</Button>
          <Button
            variant="primary"
            loading={create.isPending || update.isPending}
            loadingLabel="Kaydediliyor…"
            onClick={submit}
          >
            {product ? 'Değişiklikleri kaydet' : 'Ürünü ekle'}
          </Button>
        </>
      }
    >
      <div className={styles.form}>
        {problem ? <Banner tone="hata" title={problem} /> : null}
        <TextField
          label="Ürün adı"
          autoComplete="off"
          maxLength={120}
          placeholder="Onarıcı şampuan 250 ml"
          value={name}
          error={error('name')}
          onChange={(event) => {
            setName(event.target.value);
          }}
        />
        <div className={styles.row}>
          <TextField
            label="Ürün markası (isteğe bağlı)"
            autoComplete="off"
            maxLength={60}
            value={manufacturer}
            error={error('manufacturer')}
            onChange={(event) => {
              setManufacturer(event.target.value);
            }}
          />
          <TextField
            label="Barkod (isteğe bağlı)"
            autoComplete="off"
            inputMode="numeric"
            maxLength={40}
            value={barcode}
            error={error('barcode')}
            onChange={(event) => {
              setBarcode(event.target.value);
            }}
          />
        </div>
        <div className={styles.row}>
          <TextField
            label="Satış fiyatı"
            inputMode="decimal"
            autoComplete="off"
            suffix="₺"
            value={price}
            error={error('price')}
            onChange={(event) => {
              setPrice(event.target.value);
            }}
          />
          <TextField
            label="Satış primi (isteğe bağlı)"
            inputMode="decimal"
            autoComplete="off"
            suffix="%"
            placeholder="Personel oranı"
            hint="Boşsa personelin satış primi oranı"
            value={percent}
            error={error('percent')}
            onChange={(event) => {
              setPercent(event.target.value);
            }}
          />
        </div>
        <div className={styles.row}>
          <TextField
            label="Azalma eşiği"
            inputMode="numeric"
            autoComplete="off"
            suffix="adet"
            hint="Stok bu adede inince Azaldı"
            value={threshold}
            error={error('threshold')}
            onChange={(event) => {
              setThreshold(event.target.value);
            }}
          />
          {product ? null : (
            <TextField
              label={`Başlangıç stoku · ${branchName}`}
              inputMode="numeric"
              autoComplete="off"
              suffix="adet"
              placeholder="0"
              value={initial}
              error={error('initial')}
              onChange={(event) => {
                setInitial(event.target.value);
              }}
            />
          )}
        </div>
        <p className={styles.hint}>
          Fiyat bütün şubelerde aynıdır. Stok her şube için ayrı tutulur; öteki şubelerin stok
          girişini şube yöneticisi yapar.
        </p>
      </div>
    </Modal>
  );
}

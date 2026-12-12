import { formatMoney } from '@omvila/ui-web/format';
import { IconButton, TextField } from '@omvila/ui-web/panel';
import { useQuery } from '@tanstack/react-query';
import { Minus, Plus, Search, X } from 'lucide-react';
import { useEffect, useId, useState } from 'react';
import { useApi } from '@/app/api-context';
import { productSearchQuery } from './api';
import type { ProductSummary } from './api';
import { maxLineQuantity } from './labels';
import styles from './ProductLines.module.css';

export interface ProductLine {
  product: ProductSummary;
  quantity: number;
}

const searchDelayMs = 250;
const maxMatches = 6;

/** Satırların toplamı (kuruş). */
export function linesTotalMinor(lines: readonly ProductLine[]): number {
  return lines.reduce((sum, line) => sum + line.product.price.amountMinor * line.quantity, 0);
}

/** Satırı ekler; ürün zaten varsa adedi bir artar (aynı ürün iki satırda olamaz). */
export function addLine(lines: readonly ProductLine[], product: ProductSummary): ProductLine[] {
  return lines.some((l) => l.product.id === product.id)
    ? lines.map((l) =>
        l.product.id === product.id
          ? { ...l, quantity: Math.min(l.quantity + 1, maxLineQuantity) }
          : l,
      )
    : [...lines, { product, quantity: 1 }];
}

/**
 * Ürün satırları (salon-paneli/UrunSat, OdemeAlUrun): ad veya barkodla arama, adet − / +, satır tutarı ve kaldır.
 * Stoktan fazla adet satılabilir; satırın altında uyarı çıkar, stok eksiye düşer. Barkodla tam eşleşme Enter'la eklenir.
 */
export function ProductLines({
  branchId,
  lines,
  onChange,
}: {
  branchId: string;
  lines: readonly ProductLine[];
  onChange: (lines: ProductLine[]) => void;
}) {
  const api = useApi();
  const listId = useId();
  const [text, setText] = useState('');
  const [q, setQ] = useState('');
  useEffect(() => {
    const timer = setTimeout(() => {
      setQ(text.trim());
    }, searchDelayMs);
    return () => {
      clearTimeout(timer);
    };
  }, [text]);
  const search = useQuery({
    ...productSearchQuery(api, branchId, q),
    enabled: q !== '' && branchId !== '',
    select: (data) => data.items.slice(0, maxMatches),
  });
  const matches = q === '' ? [] : (search.data ?? []);

  const add = (product: ProductSummary) => {
    onChange(addLine(lines, product));
    setText('');
    setQ('');
  };

  const setQuantity = (productId: string, quantity: number) => {
    onChange(
      lines.map((l) =>
        l.product.id === productId
          ? { ...l, quantity: Math.max(1, Math.min(quantity, maxLineQuantity)) }
          : l,
      ),
    );
  };

  return (
    <div className={styles.lines}>
      <div className={styles.search}>
        <TextField
          label="Ürün adı veya barkodla ekle"
          hideLabel
          type="search"
          autoComplete="off"
          placeholder="Ürün adı veya barkodla ekle"
          icon={<Search size={16} />}
          aria-controls={listId}
          value={text}
          onChange={(event) => {
            setText(event.target.value);
          }}
          onKeyDown={(event) => {
            if (event.key !== 'Enter') {
              return;
            }

            event.preventDefault();
            const typed = text.trim();
            const exact =
              matches.find((p) => p.barcode === typed) ??
              (matches.length === 1 ? matches[0] : undefined);
            if (exact) {
              add(exact);
            }
          }}
        />
        {q !== '' && text.trim() !== '' ? (
          <ul id={listId} className={styles.matches} aria-label="Bulunan ürünler">
            {matches.length === 0 && !search.isPending ? (
              <li className={styles.noMatch}>{`"${q}" ile ürün yok`}</li>
            ) : null}
            {matches.map((p) => (
              <li key={p.id}>
                <button
                  type="button"
                  className={styles.match}
                  onClick={() => {
                    add(p);
                  }}
                >
                  <strong>{p.name}</strong>
                  <span className={styles.muted}>
                    {`${formatMoney(p.price)} · stokta ${String(p.stockQuantity)}`}
                  </span>
                </button>
              </li>
            ))}
          </ul>
        ) : null}
      </div>
      {lines.length > 0 ? (
        <ul className={styles.rows} aria-label="Eklenen ürünler">
          {lines.map(({ product, quantity }) => (
            <li key={product.id} className={styles.row}>
              <span className={styles.name}>
                <strong>{product.name}</strong>
                <span className={styles.muted}>
                  {`${formatMoney(product.price)} · stokta ${String(product.stockQuantity)}`}
                </span>
                {quantity > product.stockQuantity ? (
                  <span className={styles.warning}>
                    Stokta görünmüyor; satış kaydedilir, stok eksiye düşer.
                  </span>
                ) : null}
              </span>
              <span className={styles.stepper}>
                <IconButton
                  size="sm"
                  variant="secondary"
                  label={`${product.name} adedini azalt`}
                  icon={<Minus size={16} />}
                  disabled={quantity <= 1}
                  onClick={() => {
                    setQuantity(product.id, quantity - 1);
                  }}
                />
                <span className={styles.quantity} aria-label={`${product.name} adedi`}>
                  {quantity}
                </span>
                <IconButton
                  size="sm"
                  variant="secondary"
                  label={`${product.name} adedini artır`}
                  icon={<Plus size={16} />}
                  disabled={quantity >= maxLineQuantity}
                  onClick={() => {
                    setQuantity(product.id, quantity + 1);
                  }}
                />
              </span>
              <strong className={styles.amount}>
                {formatMoney({
                  amountMinor: product.price.amountMinor * quantity,
                  currency: product.price.currency,
                })}
              </strong>
              <IconButton
                size="sm"
                variant="ghost"
                label={`${product.name} satırını kaldır`}
                icon={<X size={16} />}
                onClick={() => {
                  onChange(lines.filter((l) => l.product.id !== product.id));
                }}
              />
            </li>
          ))}
        </ul>
      ) : null}
    </div>
  );
}

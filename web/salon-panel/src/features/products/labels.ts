import type { BadgeTone } from '@omvila/ui-web/panel';
import type {
  ProductListFilter,
  ProductListSummary,
  ProductStockMovement,
  ProductSummary,
} from './api';

// Ürün değerleri panele gelmediği için tek yerde (sureler-ve-ayarlar.md § Ürün satışı ve stok; sunucu PlatformDefaults).

/** `ProductDefaultLowStockThreshold`: "Azalma eşiği" alanının başlangıç değeri. */
export const defaultLowStockThreshold = 3;
/** `ProductMaxMovementQuantity`: stok hareketi ve başlangıç stoku üst sınırı. */
export const maxMovementQuantity = 9_999;

/** `ProductMaxLineQuantity`: bir satış satırında en çok adet. */
export const maxLineQuantity = 99;

/** Süzgeç çipleri; Azalan ve Tükendi yanında sayı (bloklardan). */
export function productFilters(
  summary: ProductListSummary | undefined,
): { value: ProductListFilter; label: string }[] {
  const count = (n: number | undefined) => (n ? ` ${String(n)}` : '');
  return [
    { value: 'All', label: 'Tümü' },
    { value: 'Low', label: `Azalan${count(summary?.lowStockCount)}` },
    { value: 'Out', label: `Tükendi${count(summary?.outOfStockCount)}` },
    { value: 'Archived', label: 'Arşiv' },
  ];
}

export function stockBadge(status: ProductSummary['stockStatus']): {
  label: string;
  tone: BadgeTone;
} {
  switch (status) {
    case 'Low':
      return { label: 'Azaldı', tone: 'uyari' };
    case 'Out':
      return { label: 'Tükendi', tone: 'hata' };
    default:
      return { label: 'Stokta', tone: 'notr' };
  }
}

/** "15 adet", eksi stok olduğu gibi ("−1 adet"). */
export function units(quantity: number): string {
  return `${quantity < 0 ? '−' : ''}${String(Math.abs(quantity))} adet`;
}

/** Hareket farkı: "+6", "−1". */
export function signed(delta: number): string {
  return delta > 0 ? `+${String(delta)}` : `−${String(Math.abs(delta))}`;
}

/** Hareket satırının başlığı (UrunDetay "Son hareketler"). */
export function movementTitle(movement: ProductStockMovement): string {
  const base = {
    Received: 'Giriş',
    Sold: 'Satış',
    Returned: 'İade',
    Consumed: 'Salonda kullanıldı',
    Damaged: 'Fire',
    Counted: 'Sayım düzeltmesi',
  }[movement.kind];
  if (movement.kind === 'Sold' || movement.kind === 'Returned') {
    return `${base} · ${movement.isWalkInSale ? 'randevusuz' : 'randevuda'}`;
  }

  return movement.note ? `${base} · ${movement.note}` : base;
}

import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { branchId, ownerPermissions, sessionFixture } from '../../test/fake-api';
import { productIds } from '../../test/fake-products';
import type { FakeApiOptions } from '../../test/fake-api';
import { renderApp } from '../../test/render-app';
import { movementTitle, signed, stockBadge, units } from './labels';

// Kural: dilim-11 KK14 (Kasa › Ürünler, Ürün ekle, yan panel, stok hareketi, stok sayımı); sözleşme
// manageListProducts / manageCreateProduct (Idempotency-Key) / manageGetProduct / manageUpdateProduct (If-Match) /
// manageRecordStockMovement / manageRecordStockCount. Saat: 25 Kasım 2026, İstanbul.
afterEach(() => {
  cleanup();
  localStorage.clear();
});

const nbsp = '\u00a0';
const owner = sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } });

function open(path = '/kasa/urunler', options: FakeApiOptions = {}) {
  const calls: Record<string, unknown[]> = {};
  const rendered = renderApp(path, { calls, session: owner, ...options });
  return { calls, ...rendered };
}

const block = (label: string) => {
  const summary = screen.getByRole('group', { name: 'Ürün özeti' });
  const el = within(summary).getByText(label).parentElement;
  if (!el) {
    throw new Error('Blok yok');
  }

  return el;
};

describe('ürün metinleri', () => {
  it('adet, fark, durum ve hareket başlığı', () => {
    expect(units(14)).toBe('14 adet');
    expect(units(-1)).toBe('−1 adet');
    expect(signed(6)).toBe('+6');
    expect(signed(-2)).toBe('−2');
    expect(stockBadge('Low').label).toBe('Azaldı');
    expect(stockBadge('Out').label).toBe('Tükendi');
    expect(
      movementTitle({ id: 'x', kind: 'Sold', delta: -1, occurredUtc: '', isWalkInSale: true }),
    ).toBe('Satış · randevusuz');
    expect(
      movementTitle({ id: 'x', kind: 'Damaged', delta: -1, occurredUtc: '', note: 'Kırıldı' }),
    ).toBe('Fire · Kırıldı');
  });
});

describe('Ürünler', () => {
  it('Kasa başlığındaki buton açar; bloklar, çipler ve tablo (Urunler)', async () => {
    open('/kasa');
    await userEvent.click(await screen.findByRole('button', { name: 'Ürünler' }));
    expect(await screen.findByRole('heading', { level: 1, name: 'Ürünler' })).toBeTruthy();
    expect(screen.getByText('Kasa › Merkez · stok bu şube için')).toBeTruthy();
    const nav = screen.getByRole('navigation', { name: 'Ana menü' });
    expect(within(nav).getByRole('link', { name: 'Kasa' }).getAttribute('aria-current')).toBe(
      'page',
    );
    expect(within(block('Aktif ürün')).getByText('3')).toBeTruthy();
    expect(within(block('Aktif ürün')).getByText('stokta 16 adet')).toBeTruthy();
    expect(within(block('Bu ay satılan')).getByText('13 adet')).toBeTruthy();
    expect(within(block('Azalan stok')).getByText('1 ürün tükendi')).toBeTruthy();
    expect(screen.getByRole('radio', { name: 'Azalan 1' })).toBeTruthy();
    const table = screen.getByRole('table', { name: 'Ürünler' });
    expect(within(table).getAllByRole('row')).toHaveLength(4);
    const serum = within(table).getByText('Saç serumu 50 ml').closest('tr');
    expect(serum?.textContent).toContain(`680${nbsp}₺`);
    expect(serum?.textContent).toContain('Azaldı');
    expect(
      screen.getByText('Ürün yalnız salonda satılır; fiş ve faturayı kendi kasanızdan kesersiniz.'),
    ).toBeTruthy();
    await userEvent.click(screen.getByRole('radio', { name: 'Arşiv' }));
    await waitFor(() => {
      expect(within(table).queryByText('Eski maske')).toBeTruthy();
    });
  });

  it('boş hâl (UrunlerBos)', async () => {
    open('/kasa/urunler', { products: { empty: true } });
    expect(await screen.findByRole('heading', { name: 'Henüz ürün yok' })).toBeTruthy();
    expect(screen.queryByRole('button', { name: 'Stok sayımı' })).toBeNull();
  });

  it('Ürün ekle: zorunlu alanlar, başlangıç stoku (UrunEkle)', async () => {
    const { calls } = open();
    await userEvent.click(await screen.findByRole('button', { name: 'Ürün ekle' }));
    const dialog = await screen.findByRole('dialog', { name: 'Ürün ekle' });
    await userEvent.click(within(dialog).getByRole('button', { name: 'Ürünü ekle' }));
    expect(within(dialog).getByText('Ürün adını yazın.')).toBeTruthy();
    await userEvent.type(within(dialog).getByLabelText('Ürün adı'), 'Isı koruyucu sprey');
    await userEvent.type(within(dialog).getByLabelText('Satış fiyatı'), '350');
    await userEvent.type(within(dialog).getByLabelText('Başlangıç stoku · Merkez'), '8');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Ürünü ekle' }));
    await waitFor(() => {
      expect(screen.queryByRole('dialog', { name: 'Ürün ekle' })).toBeNull();
    });
    const body = calls['/api/v1/manage/products']?.[0] as Record<string, unknown>;
    expect(body).toMatchObject({
      name: 'Isı koruyucu sprey',
      price: { amountMinor: 35_000, currency: 'TRY' },
      lowStockThreshold: 3,
      initialStock: { quantity: 8 },
    });
    expect(await screen.findByText('Isı koruyucu sprey')).toBeTruthy();
  });

  it('yan panel, stok girişi ve arşivle (UrunDetay, StokHareketi)', async () => {
    const { calls } = open();
    await userEvent.click(await screen.findByText('Onarıcı şampuan 250 ml'));
    const drawer = await screen.findByRole('dialog');
    expect(await within(drawer).findByText('Satış · randevusuz')).toBeTruthy();
    expect(within(drawer).getByText('%10')).toBeTruthy();
    await userEvent.click(within(drawer).getByRole('button', { name: 'Stok girişi' }));
    const modal = await screen.findByRole('dialog', { name: 'Stok hareketi' });
    await userEvent.type(within(modal).getByLabelText('Adet'), '6');
    expect(within(modal).getByText('14 → 20 adet')).toBeTruthy();
    await userEvent.click(within(modal).getByRole('button', { name: 'Girişi kaydet' }));
    await waitFor(() => {
      expect(calls[`/api/v1/manage/products/${productIds.shampoo}/stock-movements`]).toEqual([
        { branchId, kind: 'Received', quantity: 6, note: null },
      ]);
    });
    const panel = await screen.findByRole('dialog');
    expect(await within(panel).findByText('20 adet')).toBeTruthy();
    await userEvent.click(within(panel).getByRole('button', { name: 'Arşivle' }));
    await waitFor(() => {
      expect(screen.queryByRole('dialog')).toBeNull();
    });
  });

  it('stok sayımı: yalnız sayılan satırlar gider (StokSayimi)', async () => {
    const { calls } = open('/kasa/urunler/sayim');
    const input = await screen.findByLabelText('Saç serumu 50 ml sayılan adet');
    await userEvent.type(input, '1');
    expect(screen.getByText('1 / 3')).toBeTruthy();
    expect(screen.getAllByText('−1 adet').length).toBeGreaterThan(0);
    await userEvent.click(screen.getByRole('button', { name: 'Sayımı kaydet' }));
    expect(await screen.findByRole('heading', { level: 1, name: 'Ürünler' })).toBeTruthy();
    const body = calls['/api/v1/manage/stock-counts']?.[0] as { lines: unknown[] };
    expect(body.lines).toEqual([{ productId: productIds.serum, countedQuantity: 1 }]);
  });

  it('izni olmayan rol Ürün ekle ve Stok sayımı görmez', async () => {
    renderApp('/kasa/urunler', {
      session: sessionFixture({
        brand: { ...sessionFixture().brand, status: 'Active' },
        permissions: ownerPermissions.filter((p) => p !== 'product.manage' && p !== 'stock.manage'),
      }),
    });
    expect(await screen.findByRole('heading', { level: 1, name: 'Ürünler' })).toBeTruthy();
    await screen.findByText('Onarıcı şampuan 250 ml');
    expect(screen.queryByRole('button', { name: 'Ürün ekle' })).toBeNull();
    expect(screen.queryByRole('button', { name: 'Stok sayımı' })).toBeNull();
  });
});

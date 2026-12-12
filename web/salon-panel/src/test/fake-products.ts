import type { components } from '@omvila/api-client-ts';
import type { ManageSession } from '@/app/api';

// Sahte ürün ve stok uçları (manageListProducts, manageCreateProduct, manageGetProduct, manageUpdateProduct,
// manageRecordStockMovement, manageRecordStockCount). Veriler salon-paneli/Urunler ve UrunDetay'dan; saat 25 Kasım 2026.
type Detail = components['schemas']['ProductDetail'];
type Summary = components['schemas']['ProductSummary'];
type CreateRequest = components['schemas']['ProductCreateRequest'];
type UpdateRequest = components['schemas']['ProductUpdateRequest'];
type MovementRequest = components['schemas']['StockMovementRequest'];
type CountRequest = components['schemas']['StockCountRequest'];

type SaleDetail = components['schemas']['ProductSaleDetail'];
type SaleRequest = components['schemas']['ProductSaleRequest'];
type ReturnRequest = components['schemas']['ProductReturnRequest'];

/** Kasa satırlarının satışları (fake-sales productSaleIds ile aynı kimlikler). */
export const saleIds = {
  walkIn: '0193a8f0-0000-7000-8000-0000000c3501',
  appointment: '0193a8f0-0000-7000-8000-0000000c3502',
};

function sales(): SaleDetail[] {
  const line = (id: string, productId: string, name: string, price: number, quantity: number) => ({
    id,
    productId,
    name,
    unitPrice: tl(price),
    quantity,
    returnedQuantity: 0,
    lineTotal: tl(price * quantity),
  });
  return [
    {
      id: saleIds.appointment,
      branchId: merkez,
      customer: {
        brandCustomerId: '0193a8f0-0000-7000-8000-0000000d0000',
        fullName: 'Selin Öztürk',
      },
      appointmentId: '0193a8f0-0000-7000-8000-0000000c3601',
      sellerStaffId: null,
      sellerName: 'Defne Kaya',
      soldUtc: '2026-11-25T09:05:00Z',
      soldByName: 'Defne Kaya',
      total: tl(420),
      status: 'Recorded',
      lines: [
        line(
          '0193a8f0-0000-7000-8000-0000000c3701',
          productIds.shampoo,
          'Onarıcı şampuan 250 ml',
          420,
          1,
        ),
      ],
      payments: [],
      returns: [],
      version: 'W/"1"',
    },
    {
      id: saleIds.walkIn,
      branchId: merkez,
      sellerStaffId: null,
      sellerName: 'Mert Demir',
      soldUtc: '2026-11-25T09:40:00Z',
      soldByName: 'Mert Demir',
      total: tl(299.8),
      status: 'Recorded',
      lines: [
        line('0193a8f0-0000-7000-8000-0000000c3702', productIds.cream, 'El kremi 75 ml', 149.9, 2),
      ],
      payments: [],
      returns: [],
      version: 'W/"1"',
    },
  ];
}

/** Ürün fiyatı (kuruş); sahte tamamlama ucu alınacak tutara ekler. */
export function productPriceMinor(productId: string): number {
  return fixtures().find((p) => p.id === productId)?.price.amountMinor ?? 0;
}

export interface ProductsFakeOptions {
  /** Markada hiç ürün yok (UrunlerBos). */
  empty?: boolean;
}

const merkez = '0193a8f0-0000-7000-8000-0000000000b1';
const tl = (lira: number) => ({ amountMinor: Math.round(lira * 100), currency: 'TRY' as const });

export const productIds = {
  shampoo: '0193a8f0-0000-7000-8000-0000000c3001',
  serum: '0193a8f0-0000-7000-8000-0000000c3002',
  cream: '0193a8f0-0000-7000-8000-0000000c3003',
  archived: '0193a8f0-0000-7000-8000-0000000c3004',
};

function product(
  id: string,
  name: string,
  manufacturer: string | null,
  price: number,
  stock: number,
  sold: number,
  isActive = true,
): Detail {
  return {
    id,
    name,
    manufacturer,
    barcode: null,
    price: tl(price),
    saleCommissionPercent: null,
    lowStockThreshold: 3,
    isActive,
    stockQuantity: stock,
    stockStatus: stock <= 0 ? 'Out' : stock <= 3 ? 'Low' : 'InStock',
    soldThisMonthQuantity: sold,
    version: 'W/"1"',
    branchId: merkez,
    movements: [],
  };
}

function fixtures(): Detail[] {
  const shampoo = product(productIds.shampoo, 'Onarıcı şampuan 250 ml', 'Kérastase', 420, 14, 6);
  shampoo.barcode = '3474636397846';
  shampoo.saleCommissionPercent = 10;
  shampoo.movements = [
    {
      id: '0193a8f0-0000-7000-8000-0000000c3101',
      kind: 'Sold',
      delta: -1,
      occurredUtc: '2026-11-25T09:05:00Z',
      byName: 'Defne Kaya',
      isWalkInSale: true,
    },
    {
      id: '0193a8f0-0000-7000-8000-0000000c3102',
      kind: 'Received',
      delta: 12,
      occurredUtc: '2026-11-20T08:00:00Z',
      byName: 'Defne Kaya',
      note: 'Tedarikçi teslimatı',
    },
  ];
  return [
    shampoo,
    product(productIds.serum, 'Saç serumu 50 ml', 'Moroccanoil', 680, 2, 3),
    product(productIds.cream, 'El kremi 75 ml', null, 149.9, 0, 4),
    product(productIds.archived, 'Eski maske', null, 300, 1, 0, false),
  ];
}

const status = (stock: number, threshold: number): Summary['stockStatus'] =>
  stock <= 0 ? 'Out' : stock <= threshold ? 'Low' : 'InStock';

const toSummary = (p: Detail): Summary => {
  const copy: Partial<Detail> = { ...p };
  delete copy.branchId;
  delete copy.movements;
  return copy as Summary;
};

export function createProductsFake(session: ManageSession, options: ProductsFakeOptions = {}) {
  const items = options.empty ? [] : fixtures();
  const saleList = sales();
  let lastCountedUtc: string | null = '2026-11-01T18:00:00Z';
  const can = (permission: string) => session.permissions.includes(permission);
  const json = (code: number, body: unknown) =>
    new Response(JSON.stringify(body), {
      status: code,
      headers: { 'Content-Type': 'application/json' },
    });
  const listSummary = (): components['schemas']['ProductListSummary'] => {
    const active = items.filter((p) => p.isActive);
    return {
      activeCount: active.length,
      stockQuantity: active.reduce((sum, p) => sum + Math.max(p.stockQuantity, 0), 0),
      soldThisMonthQuantity: active.reduce((sum, p) => sum + p.soldThisMonthQuantity, 0),
      soldThisMonthAmount: tl(
        active.reduce((sum, p) => sum + p.soldThisMonthQuantity * p.price.amountMinor, 0) / 100,
      ),
      lowStockCount: active.filter((p) => p.stockStatus === 'Low').length,
      outOfStockCount: active.filter((p) => p.stockStatus === 'Out').length,
      lastCountedUtc,
      lastCountedByName: lastCountedUtc ? 'Defne Kaya' : null,
    };
  };
  const move = (
    p: Detail,
    delta: number,
    kind: Detail['movements'][number]['kind'],
    note?: string,
  ) => {
    p.stockQuantity += delta;
    p.stockStatus = status(p.stockQuantity, p.lowStockThreshold);
    p.movements.unshift({
      id: `0193a8f0-0000-7000-8000-0000000c3${String(200 + p.movements.length)}`,
      kind,
      delta,
      occurredUtc: '2026-11-25T09:30:00Z',
      byName: 'Defne Kaya',
      ...(note ? { note } : {}),
    });
  };

  return async (request: Request): Promise<Response | undefined> => {
    const url = new URL(request.url);
    const path = url.pathname;
    if (path === '/api/v1/manage/stock-counts' && request.method === 'POST') {
      if (!can('stock.manage')) {
        return json(403, { code: 'forbidden' });
      }

      const body = (await request.clone().json()) as CountRequest;
      const lines = body.lines.map((line) => {
        const p = items.find((x) => x.id === line.productId);
        if (!p) {
          throw new Error('Ürün yok');
        }

        const expected = p.stockQuantity;
        if (line.countedQuantity !== expected) {
          move(p, line.countedQuantity - expected, 'Counted');
        }

        return {
          productId: p.id,
          productName: p.name,
          expectedQuantity: expected,
          countedQuantity: line.countedQuantity,
          delta: line.countedQuantity - expected,
        };
      });
      lastCountedUtc = '2026-11-25T09:30:00Z';
      return json(201, {
        id: '0193a8f0-0000-7000-8000-0000000c3301',
        branchId: body.branchId,
        countedUtc: lastCountedUtc,
        countedByName: 'Defne Kaya',
        lines,
      });
    }

    if (path.startsWith('/api/v1/manage/product-sales')) {
      if (!can('payment.collect')) {
        return json(403, { code: 'forbidden' });
      }

      if (path === '/api/v1/manage/product-sales' && request.method === 'POST') {
        const body = (await request.clone().json()) as SaleRequest;
        const total = body.lines.reduce(
          (sum, l) => sum + productPriceMinor(l.productId) * l.quantity,
          0,
        );
        const paid = body.payments.reduce((sum, p) => sum + p.amount.amountMinor, 0);
        if (paid !== total) {
          return json(409, {
            code: 'payment_total_mismatch',
            meta: { expectedAmountMinor: total },
          });
        }

        for (const l of body.lines) {
          const p = items.find((x) => x.id === l.productId);
          if (p) {
            move(p, -l.quantity, 'Sold');
            p.soldThisMonthQuantity += l.quantity;
          }
        }

        return json(201, {
          ...saleList[1],
          id: '0193a8f0-0000-7000-8000-0000000c3503',
          total: { amountMinor: total, currency: 'TRY' },
        });
      }

      const match = /^\/api\/v1\/manage\/product-sales\/([^/]+)(\/returns)?$/.exec(path);
      const sale = saleList.find((x) => x.id === match?.[1]);
      if (!sale) {
        return json(404, { code: 'not_found' });
      }

      if (!match?.[2]) {
        return json(200, sale);
      }

      if (request.headers.get('If-Match') !== sale.version) {
        return json(412, { code: 'concurrency_conflict' });
      }

      const body = (await request.clone().json()) as ReturnRequest;
      for (const r of body.lines) {
        const line = sale.lines.find((l) => l.id === r.lineId);
        if (line) {
          line.returnedQuantity += r.quantity;
          const p = items.find((x) => x.id === line.productId);
          if (p && body.restock) {
            move(p, r.quantity, 'Returned');
          }
        }
      }

      sale.version = 'W/"2"';
      return json(201, sale);
    }

    if (!path.startsWith('/api/v1/manage/products')) {
      return undefined;
    }

    if (path === '/api/v1/manage/products' && request.method === 'GET') {
      if (!can('payment.collect')) {
        return json(403, { code: 'forbidden' });
      }

      const filter = url.searchParams.get('filter') ?? 'All';
      const q = (url.searchParams.get('q') ?? '').toLocaleLowerCase('tr');
      const rows = items
        .filter((p) =>
          filter === 'Archived'
            ? !p.isActive
            : p.isActive && (filter === 'All' || p.stockStatus === filter),
        )
        .filter((p) => q === '' || p.name.toLocaleLowerCase('tr').includes(q) || p.barcode === q)
        .map(toSummary);
      return json(200, { items: rows, nextCursor: null, summary: listSummary() });
    }

    if (path === '/api/v1/manage/products' && request.method === 'POST') {
      if (!can('product.manage')) {
        return json(403, { code: 'forbidden' });
      }

      const body = (await request.clone().json()) as CreateRequest;
      if (items.some((p) => p.isActive && p.name === body.name)) {
        return json(400, { code: 'validation_failed', errors: { name: ['already_exists'] } });
      }

      const created = product(
        `0193a8f0-0000-7000-8000-0000000c3${String(100 + items.length)}`,
        body.name,
        body.manufacturer ?? null,
        body.price.amountMinor / 100,
        0,
        0,
      );
      created.lowStockThreshold = body.lowStockThreshold ?? 3;
      created.saleCommissionPercent = body.saleCommissionPercent ?? null;
      if (body.initialStock) {
        move(created, body.initialStock.quantity, 'Received');
      } else {
        created.stockStatus = 'Out';
      }

      items.unshift(created);
      return json(201, created);
    }

    const match = /^\/api\/v1\/manage\/products\/([^/]+)(\/stock-movements)?$/.exec(path);
    const found = items.find((p) => p.id === match?.[1]);
    if (!found) {
      return json(404, { code: 'not_found' });
    }

    if (match?.[2]) {
      const body = (await request.clone().json()) as MovementRequest;
      move(
        found,
        body.kind === 'Received' ? body.quantity : -body.quantity,
        body.kind,
        body.note ?? undefined,
      );
      return json(201, found);
    }

    if (request.method === 'GET') {
      return json(200, found);
    }

    if (request.headers.get('If-Match') !== found.version) {
      return json(412, { code: 'concurrency_conflict' });
    }

    const body = (await request.clone().json()) as UpdateRequest;
    Object.assign(found, body, { version: 'W/"2"' });
    found.stockStatus = status(found.stockQuantity, found.lowStockThreshold);
    return json(200, found);
  };
}

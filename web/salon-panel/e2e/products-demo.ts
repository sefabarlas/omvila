import type { Page } from '@playwright/test';
import { calendarDemo, demoStaff } from './calendar-demo';

// Ürünler ve stok (salon-paneli/Urunler, UrunlerBos, UrunEkle, UrunDetay, StokHareketi, StokSayimi, UrunSat, UrunIade)
// tasarım verisi; saat 25 Kasım 2026. Uçlar durumlu: stok hareketi, sayım, satış ve iade stoğu değiştirir. Prism'in
// örnek ürünü tasarımdan farklı olduğu için yanıtı test verir. Kurgusal kişiler ve uydurma ürün markaları.
const cors = {
  'Access-Control-Allow-Origin': 'http://localhost:5180',
  'Access-Control-Allow-Credentials': 'true',
  'Access-Control-Expose-Headers': 'ETag',
};
const json = (body: unknown, status = 200) => ({
  status,
  contentType: 'application/json',
  headers: cors,
  body: JSON.stringify(body),
});
const tl = (kurus: number) => ({ amountMinor: kurus, currency: 'TRY' });
const branchId = '0193a8f0-0000-7000-8000-0000000000b1';
const id = (n: number) => `0193a8f0-0000-7000-8000-0000000c30${String(n).padStart(2, '0')}`;

interface Movement {
  id: string;
  kind: string;
  delta: number;
  occurredUtc: string;
  byName: string | null;
  note?: string | null;
  isWalkInSale?: boolean;
}
interface Product {
  id: string;
  name: string;
  manufacturer: string | null;
  barcode: string | null;
  price: { amountMinor: number; currency: string };
  saleCommissionPercent: number | null;
  lowStockThreshold: number;
  isActive: boolean;
  stockQuantity: number;
  stockStatus: string;
  soldThisMonthQuantity: number;
  version: string;
  branchId: string;
  movements: Movement[];
}

const status = (stock: number, threshold: number) =>
  stock <= 0 ? 'Out' : stock <= threshold ? 'Low' : 'InStock';

function product(
  n: number,
  name: string,
  manufacturer: string,
  priceMinor: number,
  stock: number,
  sold: number,
): Product {
  return {
    id: id(n),
    name,
    manufacturer,
    barcode: null,
    price: tl(priceMinor),
    saleCommissionPercent: null,
    lowStockThreshold: 3,
    isActive: true,
    stockQuantity: stock,
    stockStatus: status(stock, 3),
    soldThisMonthQuantity: sold,
    version: 'W/"1"',
    branchId,
    movements: [],
  };
}

/** Urunler tablosundaki sekiz ürün; Nem maskesi UrunDetay'daki hareketlerle. */
function demoProducts(): Product[] {
  const mask = product(2, 'Nem maskesi 200 ml', 'Lumen', 56000, 2, 6);
  mask.barcode = '8680001234574';
  mask.movements = [
    {
      id: id(51),
      kind: 'Sold',
      delta: -1,
      occurredUtc: '2026-11-25T09:05:00Z',
      byName: 'Defne Kaya',
      isWalkInSale: false,
    },
    {
      id: id(52),
      kind: 'Counted',
      delta: -1,
      occurredUtc: '2026-11-22T16:00:00Z',
      byName: 'Defne Kaya',
    },
    {
      id: id(53),
      kind: 'Received',
      delta: 6,
      occurredUtc: '2026-11-18T08:00:00Z',
      byName: 'Defne Kaya',
      note: 'Tedarikçi teslimatı',
    },
    {
      id: id(54),
      kind: 'Sold',
      delta: -2,
      occurredUtc: '2026-11-12T11:00:00Z',
      byName: 'Mert Demir',
      isWalkInSale: true,
    },
  ];
  const shampoo = product(1, 'Onarıcı şampuan 250 ml', 'Saflora', 42000, 15, 9);
  shampoo.barcode = '8690000000110';
  shampoo.saleCommissionPercent = 10;
  return [
    shampoo,
    mask,
    product(3, 'Argan bakım yağı 100 ml', 'Saflora', 69000, 0, 4),
    product(4, 'Isı koruyucu sprey 150 ml', 'Lumen', 38000, 11, 7),
    product(5, 'Mor şampuan 300 ml', 'Lumen', 45000, 3, 5),
    product(6, 'Kıvırcık şekillendirici krem', 'Saflora', 34000, 8, 3),
    product(7, 'El kremi 75 ml', 'Ardıç', 14990, 24, 12),
    product(8, 'Tırnak bakım yağı 15 ml', 'Ardıç', 18990, 6, 0),
  ];
}

/** KasaUrun satırlarının satışları (cash-demo productRows ile aynı kimlikler). */
export const productSaleIds = {
  walkIn: '0193a8f0-0000-7000-8000-0000000c3501',
  appointment: '0193a8f0-0000-7000-8000-0000000c3502',
};

function demoSales() {
  const line = (n: number, productId: string, name: string, price: number, quantity: number) => ({
    id: `0193a8f0-0000-7000-8000-0000000c37${String(n).padStart(2, '0')}`,
    productId,
    name,
    unitPrice: tl(price),
    quantity,
    returnedQuantity: 0,
    lineTotal: tl(price * quantity),
  });
  const payment = (amount: number, method: string, paidUtc: string) => ({
    id: `0193a8f0-0000-7000-8000-0000000c38${method === 'Cash' ? '01' : '02'}`,
    branchId,
    method,
    amount: tl(amount),
    isDeposit: false,
    status: 'Recorded',
    paidUtc,
    purpose: 'ProductSale',
    recordedAfterDayClose: false,
  });
  return [
    {
      id: productSaleIds.appointment,
      branchId,
      customer: {
        brandCustomerId: '0193a8f0-0000-7000-8000-0000000000d2',
        fullName: 'Selin Öztürk',
      },
      appointmentId: '0193a8f0-0000-7000-8000-000000000001',
      sellerStaffId: null,
      sellerName: 'Defne Kaya',
      soldUtc: '2026-11-25T09:05:00Z',
      soldByName: 'Defne Kaya',
      total: tl(42000),
      status: 'Recorded',
      lines: [line(1, id(1), 'Onarıcı şampuan 250 ml', 42000, 1)],
      payments: [payment(42000, 'Card', '2026-11-25T09:05:00Z')],
      returns: [] as unknown[],
      version: 'W/"1"',
    },
    {
      id: productSaleIds.walkIn,
      branchId,
      sellerStaffId: null,
      sellerName: 'Mert Demir',
      soldUtc: '2026-11-25T09:40:00Z',
      soldByName: 'Mert Demir',
      total: tl(29980),
      status: 'Recorded',
      lines: [line(2, id(7), 'El kremi 75 ml', 14990, 2)],
      payments: [payment(29980, 'Cash', '2026-11-25T09:40:00Z')],
      returns: [] as unknown[],
      version: 'W/"1"',
    },
  ];
}

const summaryKeys = new Set([
  'id',
  'name',
  'manufacturer',
  'barcode',
  'price',
  'saleCommissionPercent',
  'lowStockThreshold',
  'isActive',
  'stockQuantity',
  'stockStatus',
  'soldThisMonthQuantity',
  'version',
]);
const toSummary = (p: Product) =>
  Object.fromEntries(Object.entries(p).filter(([key]) => summaryKeys.has(key)));

/** Ürünler uçları; `empty` UrunlerBos. Takvim demosunun oturumu (sahip) ve saati. */
export async function productsDemo(page: Page, options: { empty?: boolean } = {}) {
  await calendarDemo(page);
  await productRoutes(page, options);
}

/** Yalnız ürün, sayım ve ürün satışı uçları (OdemeAlUrun ve KasaUrun'da diğer demoların üstüne). */
export async function productRoutes(page: Page, { empty = false }: { empty?: boolean } = {}) {
  const items = empty ? [] : demoProducts();
  const sales = demoSales();
  // Satışın şubesi oturumdaki şube (Prism'in şube kimliği): iade penceresi şube adını oradan okur.
  page.on('request', (request) => {
    const branch = new URL(request.url()).searchParams.get('branchId');
    if (branch) for (const sale of sales) sale.branchId = branch;
  });
  let lastCountedUtc: string | null = empty ? null : '2026-11-22T16:00:00Z';
  const move = (p: Product, delta: number, kind: string, note?: string | null) => {
    p.stockQuantity += delta;
    p.stockStatus = status(p.stockQuantity, p.lowStockThreshold);
    p.movements.unshift({
      id: `0193a8f0-0000-7000-8000-0000000c39${String(p.movements.length).padStart(2, '0')}`,
      kind,
      delta,
      occurredUtc: '2026-11-25T09:10:00Z',
      byName: 'Defne Kaya',
      note: note ?? null,
      isWalkInSale: kind === 'Sold',
    });
  };
  const summary = () => {
    const active = items.filter((p) => p.isActive);
    return {
      activeCount: active.length,
      stockQuantity: active.reduce((sum, p) => sum + Math.max(p.stockQuantity, 0), 0),
      soldThisMonthQuantity: empty ? 0 : 46,
      soldThisMonthAmount: tl(empty ? 0 : 1762880),
      lowStockCount: empty ? 0 : 3,
      outOfStockCount: active.filter((p) => p.stockStatus === 'Out').length,
      lastCountedUtc,
      lastCountedByName: lastCountedUtc ? 'Defne Kaya' : null,
    };
  };

  // Satan personel seçimi takvim demosunun personeliyle (Prism'in personel kimlikleri randevudakiyle aynı değil).
  await page.route(/\/api\/v1\/manage\/staff(\?.*)?$/, (route) =>
    route.request().method() !== 'GET'
      ? route.fallback()
      : route.fulfill(
          json({
            items: demoStaff.map((s) => ({
              id: s.staffId,
              fullName: s.fullName,
              calendarColor: s.calendarColor,
              isBookableOnline: true,
              isActive: true,
              branchIds: [],
            })),
          }),
        ),
  );
  await page.route(
    /\/api\/v1\/manage\/(products|stock-counts|product-sales)(\/.*)?(\?.*)?$/,
    async (route) => {
      const request = route.request();
      if (request.method() === 'OPTIONS') {
        await route.fallback();
        return;
      }

      const url = new URL(request.url());
      const path = url.pathname;
      const method = request.method();

      if (path === '/api/v1/manage/stock-counts' && method === 'POST') {
        const body = request.postDataJSON() as {
          branchId: string;
          lines: { productId: string; countedQuantity: number }[];
        };
        const lines = body.lines.map((line) => {
          const p = items.find((x) => x.id === line.productId);
          const expected = p?.stockQuantity ?? 0;
          if (p && line.countedQuantity !== expected) {
            move(p, line.countedQuantity - expected, 'Counted');
          }
          return {
            productId: line.productId,
            productName: p?.name ?? '',
            expectedQuantity: expected,
            countedQuantity: line.countedQuantity,
            delta: line.countedQuantity - expected,
          };
        });
        lastCountedUtc = '2026-11-25T09:10:00Z';
        await route.fulfill(
          json(
            {
              id: '0193a8f0-0000-7000-8000-0000000c3301',
              branchId: body.branchId,
              countedUtc: lastCountedUtc,
              countedByName: 'Defne Kaya',
              lines,
            },
            201,
          ),
        );
        return;
      }

      if (path === '/api/v1/manage/product-sales' && method === 'POST') {
        const body = request.postDataJSON() as {
          lines: { productId: string; quantity: number }[];
        };
        let total = 0;
        for (const line of body.lines) {
          const p = items.find((x) => x.id === line.productId);
          if (p) {
            total += p.price.amountMinor * line.quantity;
            move(p, -line.quantity, 'Sold');
            p.soldThisMonthQuantity += line.quantity;
          }
        }
        await route.fulfill(
          json({ ...sales[1], id: '0193a8f0-0000-7000-8000-0000000c3503', total: tl(total) }, 201),
        );
        return;
      }

      const saleMatch = /^\/api\/v1\/manage\/product-sales\/([^/]+)(\/returns)?$/.exec(path);
      if (saleMatch) {
        const sale = sales.find((x) => x.id === saleMatch[1]);
        if (!sale) {
          await route.fulfill(json({ code: 'not_found' }, 404));
          return;
        }
        if (saleMatch[2]) {
          const body = request.postDataJSON() as {
            lines: { lineId: string; quantity: number }[];
            restock: boolean;
          };
          for (const r of body.lines) {
            const line = sale.lines.find((l) => l.id === r.lineId);
            if (line) {
              line.returnedQuantity += r.quantity;
              const p = items.find((x) => x.id === line.productId);
              if (p && body.restock) move(p, r.quantity, 'Returned');
            }
          }
          Object.assign(sale, { status: 'PartiallyReturned', version: 'W/"2"' });
          await route.fulfill(json(sale));
          return;
        }
        await route.fulfill(json(sale));
        return;
      }

      if (path === '/api/v1/manage/products' && method === 'GET') {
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
        await route.fulfill(json({ items: rows, nextCursor: null, summary: summary() }));
        return;
      }

      if (path === '/api/v1/manage/products' && method === 'POST') {
        const body = request.postDataJSON() as {
          name: string;
          manufacturer?: string | null;
          price: { amountMinor: number };
          initialStock?: { quantity: number } | null;
        };
        const created = product(
          20 + items.length,
          body.name,
          body.manufacturer ?? '',
          body.price.amountMinor,
          0,
          0,
        );
        if (body.initialStock) move(created, body.initialStock.quantity, 'Received');
        else created.stockStatus = 'Out';
        items.unshift(created);
        await route.fulfill(json(created, 201));
        return;
      }

      const match = /^\/api\/v1\/manage\/products\/([^/]+)(\/stock-movements)?$/.exec(path);
      const found = items.find((p) => p.id === match?.[1]);
      if (!found) {
        await route.fulfill(json({ code: 'not_found' }, 404));
        return;
      }

      if (match?.[2]) {
        const body = request.postDataJSON() as { kind: string; quantity: number; note?: string };
        move(
          found,
          body.kind === 'Received' ? body.quantity : -body.quantity,
          body.kind,
          body.note,
        );
        await route.fulfill(json(found, 201));
        return;
      }

      if (method === 'PATCH') {
        Object.assign(found, request.postDataJSON(), { version: 'W/"2"' });
        found.stockStatus = status(found.stockQuantity, found.lowStockThreshold);
      }

      await route.fulfill(json(found));
    },
  );
}

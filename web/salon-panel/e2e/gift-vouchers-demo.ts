import type { Page } from '@playwright/test';
import { calendarDemo } from './calendar-demo';

// Hediye çekleri (salon-paneli/HediyeCekleri, HediyeCekleriBos, HediyeCekiSat, HediyeCekiOlustu, HediyeCekiDetay,
// OdemeAlHediyeCeki) tasarım verisi; saat 25 Kasım 2026. Uçlar durumlu: satış listeye eklenir, iptal durumu değiştirir.
// Prism'in örnek çeki tasarımdan farklı olduğu için yanıtı test verir. Kurgusal kişiler.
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
const tl = (lira: number) => ({ amountMinor: lira * 100, currency: 'TRY' });
const branchId = '0193a8f0-0000-7000-8000-0000000000b1';
const customer = (n: number, fullName: string) => ({
  brandCustomerId: `0193a8f0-0000-7000-8000-0000000c4d${String(n).padStart(2, '0')}`,
  fullName,
});

type Voucher = Record<string, unknown> & {
  id: string;
  code: string;
  status: string;
  redemptions: unknown[];
  balance: { amountMinor: number };
};

function voucher(
  n: number,
  displayCode: string,
  amount: number,
  balance: number,
  soldOn: string,
  expiresOn: string,
  purchaser: string | null,
  status = 'Active',
): Voucher {
  return {
    id: `0193a8f0-0000-7000-8000-0000000c4a${String(n).padStart(2, '0')}`,
    code: displayCode.replace('-', ''),
    displayCode,
    branchId,
    branchName: 'Kadıköy',
    amount: tl(amount),
    balance: tl(balance),
    soldUtc: `${soldOn}T09:00:00Z`,
    expiresOn,
    ...(purchaser ? { purchaser: customer(n, purchaser) } : {}),
    status,
    version: 'W/"1"',
    paymentMethod: 'Cash',
    soldByName: null,
    cancelledUtc: null,
    cancelledByName: null,
    cancelReason: null,
    redemptions: [],
  };
}

function demoVouchers(): Voucher[] {
  const partial = voucher(4, 'H4QA-9VJX', 2000, 1250, '2026-10-14', '2027-10-14', 'Ayşe Yılmaz');
  partial.redemptions = [
    {
      id: '0193a8f0-0000-7000-8000-0000000c4b01',
      appointmentId: '0193a8f0-0000-7000-8000-0000000c4c01',
      branchId,
      amount: tl(450),
      redeemedUtc: '2026-11-22T10:00:00Z',
      customer: customer(11, 'Selin Öztürk'),
      serviceNames: ['Boya', 'Fön'],
    },
    {
      id: '0193a8f0-0000-7000-8000-0000000c4b02',
      appointmentId: '0193a8f0-0000-7000-8000-0000000c4c02',
      branchId,
      amount: tl(300),
      redeemedUtc: '2026-11-03T10:00:00Z',
      customer: customer(12, 'Derya Şahin'),
      serviceNames: ['Saç kesimi'],
    },
  ];
  return [
    voucher(1, '7K4M-Q2PX', 1000, 1000, '2026-11-25', '2027-11-25', 'Nur Ateş'),
    voucher(2, 'R8TD-3HWN', 1500, 1500, '2026-11-18', '2027-11-18', 'Melis Tunç'),
    voucher(3, 'MZ6P-K7CE', 500, 500, '2026-11-02', '2027-05-02', null),
    partial,
    voucher(5, 'C2XW-T5RB', 750, 750, '2026-06-09', '2026-12-09', 'Hande Er'),
    voucher(6, 'PN3F-8LKD', 1000, 300, '2026-06-01', '2026-12-01', null),
    voucher(7, 'B7GH-2MRT', 600, 0, '2026-08-01', '2027-08-01', null, 'Redeemed'),
  ];
}

const summary = {
  activeCount: 18,
  activeBalance: tl(21350),
  soldThisMonthCount: 9,
  soldThisMonthAmount: tl(10500),
  expiringSoonCount: 3,
  redeemedThisMonth: tl(6840),
};

const summaryKeys = [
  'id',
  'code',
  'displayCode',
  'branchId',
  'branchName',
  'amount',
  'balance',
  'soldUtc',
  'expiresOn',
  'purchaser',
  'status',
  'version',
];
const toSummary = (v: Voucher) =>
  Object.fromEntries(Object.entries(v).filter(([key]) => summaryKeys.includes(key)));

/** Hediye çekleri uçları; `empty` HediyeCekleriBos. Takvim demosunun oturumu (sahip) ve saati. */
export async function giftVouchersDemo(page: Page, options: { empty?: boolean } = {}) {
  await calendarDemo(page);
  await giftVoucherRoutes(page, options);
}

/** Yalnız hediye çeki uçları (OdemeAlHediyeCeki'de checkoutDemo'nun üstüne). */
export async function giftVoucherRoutes(page: Page, { empty = false }: { empty?: boolean } = {}) {
  const items = empty ? [] : demoVouchers();
  await page.route(/\/api\/v1\/manage\/gift-vouchers(\/.*)?(\?.*)?$/, async (route) => {
    const request = route.request();
    if (request.method() === 'OPTIONS') {
      await route.fallback();
      return;
    }

    const url = new URL(request.url());
    const path = url.pathname;
    if (path === '/api/v1/manage/gift-vouchers' && request.method() === 'GET') {
      const status = url.searchParams.get('status') ?? 'Active';
      const q = (url.searchParams.get('q') ?? '').toUpperCase();
      const rows = items
        .filter((v) => status === 'All' || v.status === status)
        .filter((v) => q === '' || v.code.includes(q))
        .map(toSummary);
      await route.fulfill(
        json({
          items: rows,
          nextCursor: null,
          summary: empty
            ? {
                activeCount: 0,
                activeBalance: tl(0),
                soldThisMonthCount: 0,
                soldThisMonthAmount: tl(0),
                expiringSoonCount: 0,
                redeemedThisMonth: tl(0),
              }
            : summary,
        }),
      );
      return;
    }

    if (path === '/api/v1/manage/gift-vouchers' && request.method() === 'POST') {
      const body = request.postDataJSON() as {
        amount: { amountMinor: number };
        paymentMethod: string;
        purchaserCustomerId?: string | null;
      };
      const lira = body.amount.amountMinor / 100;
      const sold = voucher(20, '7K4M-Q2PX', lira, lira, '2026-11-25', '2027-11-25', null);
      Object.assign(sold, {
        id: '0193a8f0-0000-7000-8000-0000000c4a20',
        paymentMethod: body.paymentMethod,
        ...(body.purchaserCustomerId
          ? { purchaser: { brandCustomerId: body.purchaserCustomerId, fullName: 'Nur Ateş' } }
          : {}),
      });
      // Tasarımdaki kod (7K4M-Q2PX) listede zaten var: satış o satırın yerine geçer.
      const same = items.findIndex((v) => v.code === sold.code);
      if (same >= 0) items.splice(same, 1);
      items.unshift(sold);
      await route.fulfill(json(sold, 201));
      return;
    }

    if (path === '/api/v1/manage/gift-vouchers/lookup') {
      const code = (url.searchParams.get('code') ?? '').replace(/[^0-9a-z]/gi, '').toUpperCase();
      const found = items.find((v) => v.code === code);
      await route.fulfill(found ? json(toSummary(found)) : json({ code: 'not_found' }, 404));
      return;
    }

    const match = /^\/api\/v1\/manage\/gift-vouchers\/([^/]+)(\/cancel)?$/.exec(path);
    const found = items.find((v) => v.id === match?.[1]);
    if (!found) {
      await route.fulfill(json({ code: 'not_found' }, 404));
      return;
    }

    if (match?.[2]) {
      const { reason } = request.postDataJSON() as { reason: string };
      Object.assign(found, {
        status: 'Cancelled',
        cancelReason: reason,
        cancelledUtc: '2026-11-25T09:30:00Z',
        version: 'W/"2"',
      });
    }

    await route.fulfill(json(found));
  });
}

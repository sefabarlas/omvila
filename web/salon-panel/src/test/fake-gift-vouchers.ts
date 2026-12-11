import type { components } from '@omvila/api-client-ts';
import type { ManageSession } from '@/app/api';

// Sahte hediye çeki uçları (manageListGiftVouchers, manageSellGiftVoucher, manageGetGiftVoucher,
// manageLookupGiftVoucher, manageCancelGiftVoucher). Veriler salon-paneli/HediyeCekleri ve HediyeCekiDetay'dan;
// saat 25 Kasım 2026.
type Summary = components['schemas']['GiftVoucherSummary'];
type Detail = components['schemas']['GiftVoucherDetail'];
type SaleRequest = components['schemas']['GiftVoucherSaleRequest'];

export interface GiftVouchersFakeOptions {
  /** Markada hiç çek yok (HediyeCekleriBos). */
  empty?: boolean;
}

const merkez = '0193a8f0-0000-7000-8000-0000000000b1';
const tl = (lira: number) => ({ amountMinor: lira * 100, currency: 'TRY' as const });
const customer = (n: number, fullName: string) => ({
  brandCustomerId: `0193a8f0-0000-7000-8000-00000000d${String(n).padStart(3, '0')}`,
  fullName,
});

export const giftVoucherIds = {
  unused: '0193a8f0-0000-7000-8000-0000000c4001',
  partial: '0193a8f0-0000-7000-8000-0000000c4004',
  expiring: '0193a8f0-0000-7000-8000-0000000c4005',
  redeemed: '0193a8f0-0000-7000-8000-0000000c4007',
};

function voucher(
  id: string,
  code: string,
  amount: number,
  balance: number,
  soldOn: string,
  expiresOn: string,
  status: Summary['status'],
  purchaser?: Summary['purchaser'],
): Detail {
  return {
    id,
    code: code.replace('-', ''),
    displayCode: code,
    branchId: merkez,
    branchName: 'Merkez',
    amount: tl(amount),
    balance: tl(balance),
    soldUtc: `${soldOn}T09:00:00Z`,
    expiresOn,
    ...(purchaser ? { purchaser } : {}),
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

function fixtures(): Detail[] {
  const partial = voucher(
    giftVoucherIds.partial,
    'H4QA-9VJX',
    2000,
    1250,
    '2026-10-14',
    '2027-10-14',
    'Active',
    customer(3, 'Ayşe Yılmaz'),
  );
  partial.redemptions = [
    {
      id: '0193a8f0-0000-7000-8000-0000000c4101',
      appointmentId: '0193a8f0-0000-7000-8000-0000000c4201',
      branchId: merkez,
      amount: tl(450),
      redeemedUtc: '2026-11-22T10:00:00Z',
      customer: customer(1, 'Selin Öztürk'),
      serviceNames: ['Boya', 'Fön'],
    },
    {
      id: '0193a8f0-0000-7000-8000-0000000c4102',
      appointmentId: '0193a8f0-0000-7000-8000-0000000c4202',
      branchId: merkez,
      amount: tl(300),
      redeemedUtc: '2026-11-03T10:00:00Z',
      customer: customer(2, 'Derya Şahin'),
      serviceNames: ['Saç kesimi'],
    },
  ];
  return [
    voucher(
      giftVoucherIds.unused,
      '7K4M-Q2PX',
      1000,
      1000,
      '2026-11-25',
      '2027-11-25',
      'Active',
      customer(4, 'Nur Ateş'),
    ),
    voucher(
      '0193a8f0-0000-7000-8000-0000000c4002',
      'R8TD-3HWN',
      1500,
      1500,
      '2026-11-18',
      '2027-11-18',
      'Active',
    ),
    partial,
    voucher(giftVoucherIds.expiring, 'C2XW-T5RB', 750, 750, '2025-12-09', '2026-12-09', 'Active'),
    voucher(giftVoucherIds.redeemed, 'PN3F-8LKD', 500, 0, '2026-06-01', '2026-12-01', 'Redeemed'),
    voucher(
      '0193a8f0-0000-7000-8000-0000000c4008',
      'MZ6P-K7CE',
      500,
      500,
      '2026-01-02',
      '2026-07-02',
      'Expired',
    ),
  ];
}

const summary = (items: readonly Detail[]): components['schemas']['GiftVoucherListSummary'] => {
  const active = items.filter((v) => v.status === 'Active');
  return {
    activeCount: active.length,
    activeBalance: tl(active.reduce((sum, v) => sum + v.balance.amountMinor, 0) / 100),
    soldThisMonthCount: 2,
    soldThisMonthAmount: tl(2500),
    expiringSoonCount: 1,
    redeemedThisMonth: tl(450),
  };
};

const toSummary = (v: Detail): Summary => ({
  id: v.id,
  code: v.code,
  displayCode: v.displayCode,
  branchId: v.branchId,
  branchName: v.branchName,
  amount: v.amount,
  balance: v.balance,
  soldUtc: v.soldUtc,
  expiresOn: v.expiresOn,
  ...(v.purchaser ? { purchaser: v.purchaser } : {}),
  status: v.status,
  version: v.version,
});

export function createGiftVouchersFake(
  session: ManageSession,
  options: GiftVouchersFakeOptions = {},
) {
  const items = options.empty ? [] : fixtures();
  const can = (permission: string) => session.permissions.includes(permission);
  const json = (status: number, body: unknown) =>
    new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

  return async (request: Request): Promise<Response | undefined> => {
    const url = new URL(request.url);
    const path = url.pathname;
    if (!path.startsWith('/api/v1/manage/gift-vouchers')) {
      return undefined;
    }

    if (!can('payment.collect')) {
      return json(403, { code: 'forbidden' });
    }

    if (path === '/api/v1/manage/gift-vouchers' && request.method === 'GET') {
      const status = url.searchParams.get('status') ?? 'Active';
      const q = (url.searchParams.get('q') ?? '').toUpperCase();
      const rows = items
        .filter((v) => status === 'All' || v.status === status)
        .filter((v) => q === '' || v.code.includes(q))
        .map(toSummary);
      return json(200, { items: rows, nextCursor: null, summary: summary(items) });
    }

    if (path === '/api/v1/manage/gift-vouchers' && request.method === 'POST') {
      const body = (await request.clone().json()) as SaleRequest;
      const sold = voucher(
        `0193a8f0-0000-7000-8000-0000000c4${String(100 + items.length)}`,
        'W3NB-6TQA',
        body.amount.amountMinor / 100,
        body.amount.amountMinor / 100,
        '2026-11-25',
        '2027-11-25',
        'Active',
        body.purchaserCustomerId ? customer(9, 'Selin Öztürk') : undefined,
      );
      sold.paymentMethod = body.paymentMethod;
      items.unshift(sold);
      return json(201, sold);
    }

    if (path === '/api/v1/manage/gift-vouchers/lookup') {
      const code = (url.searchParams.get('code') ?? '').replace(/[^0-9a-z]/gi, '').toUpperCase();
      const found = items.find((v) => v.code === code);
      return found ? json(200, toSummary(found)) : json(404, { code: 'not_found' });
    }

    const match = /^\/api\/v1\/manage\/gift-vouchers\/([^/]+)(\/cancel)?$/.exec(path);
    const found = items.find((v) => v.id === match?.[1]);
    if (!found) {
      return json(404, { code: 'not_found' });
    }

    if (match?.[2] === undefined) {
      return json(200, found);
    }

    if (request.headers.get('If-Match') !== found.version) {
      return json(412, { code: 'concurrency_conflict' });
    }

    if (found.status !== 'Active' || found.redemptions.length > 0) {
      return json(409, { code: 'invalid_state_transition' });
    }

    const { reason } = (await request.clone().json()) as { reason: string };
    Object.assign(found, {
      status: 'Cancelled',
      cancelReason: reason,
      cancelledUtc: '2026-11-25T09:30:00Z',
      version: 'W/"2"',
    });
    return json(200, found);
  };
}

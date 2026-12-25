import type { components } from '@omvila/api-client-ts';
import type { AdminPermission, AdminSession } from '@/app/api';
import { appVersionRoute } from './fake-app-versions';
import type { AppVersionFakeOptions } from './fake-app-versions';
import { platformRoute } from './fake-platform';
import type { PlatformFakeOptions } from './fake-platform';

// Test için sahte admin API: üretilmiş istemcinin fetch'i yerine geçer (gerçek ağ yok). Veriler sözleşme örnekleriyle
// ve platform-paneli tasarımlarıyla aynı.
type Schemas = components['schemas'];

export const supportPermissions: AdminPermission[] = [
  'platform.brands.view',
  'platform.payments.match',
  'platform.sms-senders.decide',
  'platform.plans.view',
  'platform.audit.view',
  'platform.app-versions.view',
];
export const adminPermissions: AdminPermission[] = [
  ...supportPermissions,
  'platform.brands.manage',
  'platform.credits.grant',
  'platform.plans.manage',
  'platform.billing.manage',
  'platform.audit.export',
  'platform.app-versions.manage',
];

export const financePermissions: AdminPermission[] = [
  'platform.brands.view',
  'platform.payments.match',
  'platform.plans.view',
  'platform.plans.manage',
  'platform.billing.manage',
  'platform.audit.view',
  'platform.app-versions.view',
];

const rolePermissions: Record<AdminSession['role'], AdminPermission[]> = {
  PlatformAdmin: adminPermissions,
  PlatformSupport: supportPermissions,
  PlatformFinance: financePermissions,
};

export function sessionFixture(role: AdminSession['role'] = 'PlatformSupport'): AdminSession {
  return {
    user: {
      id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa101',
      fullName: 'Ayşe Demir',
      phoneMasked: '0532 *** ** 20',
    },
    role,
    permissions: rolePermissions[role],
    pendingApprovalCount: 7,
  };
}

export const overviewFixture: Schemas['AdminOverview'] = {
  generatedUtc: '2026-11-20T07:00:00Z',
  activeBrands: { count: 412, newThisMonth: 18 },
  pendingApprovals: { total: 7, paymentNotices: 5, smsSenders: 2 },
  trialing: { count: 64, endingThisWeek: 9 },
  pastDue: { count: 11, readOnlySoon: 3 },
  funnel: {
    windowDays: 30,
    signedUp: 120,
    addedServices: 86,
    setWorkingHours: 71,
    firstOnlineAppointment: 44,
  },
  attentionBrands: [
    {
      brandId: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa201',
      brandName: 'Berber Kaan',
      industryCode: 'barber',
      city: 'Ankara',
      planName: 'Salon',
      reason: 'PastDue',
      pastDueDays: 6,
      trialDaysLeft: null,
      branchCount: 1,
      appointmentsThisMonth: 0,
    },
    {
      brandId: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa202',
      brandName: 'Nail Studio Moda',
      industryCode: 'nail',
      city: 'İstanbul',
      planName: 'Salon',
      reason: 'CreditsDepleted',
      pastDueDays: null,
      trialDaysLeft: null,
      branchCount: 1,
      appointmentsThisMonth: 38,
    },
  ],
};

export const brandId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5001';

const brandItem = (
  id: string,
  name: string,
  patch: Partial<Schemas['AdminBrandListItem']> = {},
): Schemas['AdminBrandListItem'] => ({
  id,
  name,
  industryCode: 'hair_salon',
  city: 'İstanbul',
  brandStatus: 'Active',
  planCode: 'salon',
  planName: 'Salon',
  subscriptionStatus: 'Active',
  trialDaysLeft: null,
  pastDueDays: null,
  branchCount: 1,
  appointmentsThisMonth: 38,
  creditBalance: 500,
  depositEnabled: false,
  attention: [],
  ...patch,
});

export const brandsFixture: Schemas['AdminBrandListItem'][] = [
  brandItem(brandId, 'Kuaför Defne', {
    subscriptionStatus: 'Trialing',
    trialDaysLeft: 9,
    branchCount: 2,
    appointmentsThisMonth: 412,
    depositEnabled: true,
  }),
  brandItem('0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa201', 'Berber Kaan', {
    industryCode: 'barber',
    city: 'Ankara',
    subscriptionStatus: 'PastDue',
    pastDueDays: 6,
    appointmentsThisMonth: 0,
    attention: [{ reason: 'PastDue', days: 6 }, { reason: 'Inactive' }],
  }),
  brandItem('0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa204', 'Saç Atölyesi', {
    city: 'İzmir',
    subscriptionStatus: 'ReadOnly',
    appointmentsThisMonth: 0,
  }),
];

export const creditTransactions: Schemas['AdminCreditTransaction'][] = [
  {
    id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa301',
    occurredUtc: '2026-11-18T12:00:00Z',
    type: 'Purchase',
    credits: 1000,
    balanceAfter: 1240,
    note: null,
  },
  {
    id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa302',
    occurredUtc: '2026-11-18T06:00:00Z',
    type: 'Usage',
    credits: -46,
    balanceAfter: 240,
    note: null,
  },
  {
    id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa303',
    occurredUtc: '2026-11-11T09:00:00Z',
    type: 'TrialGift',
    credits: 500,
    balanceAfter: 500,
    note: null,
  },
];

export const brandDetailFixture: Schemas['AdminBrandDetail'] = {
  id: brandId,
  name: 'Kuaför Defne',
  slug: 'kuafor-defne',
  industryCode: 'hair_salon',
  city: 'İstanbul',
  brandStatus: 'Active',
  createdUtc: '2026-11-11T09:00:00Z',
  bookingUrl: 'https://omvila.com/kuafor-defne',
  owner: { fullName: 'Defne Kaya', phoneMasked: '0532 *** ** 05' },
  branches: [
    { id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01', name: 'Kadıköy' },
    { id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a02', name: 'Moda' },
  ],
  activeStaffCount: 6,
  customerCount: 1284,
  googleCalendarConnectedStaffCount: 3,
  smsSender: { name: 'KUAFORDEFNE', status: 'None', effectiveName: 'OMVILA' },
  subscription: {
    status: 'Trialing',
    planCode: 'salon',
    planName: 'Salon',
    billingCycle: 'Monthly',
    paymentMethod: 'BankTransfer',
    trialEndsOn: '2026-11-29',
    trialDaysLeft: 9,
    pastDueSince: null,
    readOnlyOn: null,
    transferCode: 'ABN-KD-1125',
    pendingNoticeId: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f9b01',
    pendingNoticeNotifiedUtc: '2026-11-18T11:20:00Z',
  },
  credits: { balance: 1240, estimatedDaysLeft: 26 },
  appointmentsThisMonth: { count: 412, onlinePercent: 61 },
  recentCreditTransactions: creditTransactions,
  onboarding: null,
  timeline: {
    signedUpUtc: '2026-11-11T07:24:00Z',
    firstServiceUtc: '2026-11-11T07:41:00Z',
    firstAppointmentUtc: '2026-11-11T08:05:00Z',
    firstOnlineAppointmentUtc: '2026-11-12T06:18:00Z',
    firstSubscriptionPaymentUtc: null,
  },
  lastSignIn: { signedInUtc: '2026-11-20T06:12:00Z', fullName: 'Defne Kaya' },
  attention: [],
  hasBrandEmail: true,
  suspension: null,
  suspensionImpact: { upcomingAppointmentCount: 18, pendingAppointmentCount: 3 },
  version: 'W/"5120"',
};

/** Askıdaki marka (PMarkaDetayAskida). */
export const suspendedBrandPatch: Partial<Schemas['AdminBrandDetail']> = {
  brandStatus: 'Suspended',
  suspension: {
    suspendedUtc: '2026-11-20T11:10:00Z',
    suspendedByName: 'Kerem Öz',
    noticeGiven: true,
    messageToBrand:
      'Kaporası alınan randevuların verilmediğine dair şikâyetler aldık. Görüşmek için bize yazın.',
    reason: 'Üç müşteri şikâyeti; 18 Kasım’da telefonla uyarıldı.',
    unmarkedAppointmentCount: 4,
  },
};

/** Yalnız kaydolmuş marka (PMarkaDetayKurulum). */
export const newBrandPatch: Partial<Schemas['AdminBrandDetail']> = {
  onboarding: {
    checklist: {
      completedCount: 1,
      totalCount: 5,
      steps: [
        { key: 'BusinessCreated', done: true },
        { key: 'WorkingHours', done: false },
        { key: 'Services', done: false },
        { key: 'Staff', done: false },
        { key: 'ShareBookingLink', done: false },
      ],
    },
    canTakeBookings: false,
  },
  timeline: {
    signedUpUtc: '2026-11-16T19:35:00Z',
    firstServiceUtc: null,
    firstAppointmentUtc: null,
    firstOnlineAppointmentUtc: null,
    firstSubscriptionPaymentUtc: null,
  },
  appointmentsThisMonth: { count: 0, onlinePercent: null },
  lastSignIn: { signedInUtc: '2026-11-16T19:36:00Z', fullName: 'Defne Kaya' },
};

/** Etkinlik sekmesi (PMarkaDetayEtkinlik). */
export const sessionsFixture: Schemas['AdminBrandSessionPage'] = {
  items: [
    {
      id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb102',
      fullName: 'Defne Kaya',
      role: 'Owner',
      client: 'Web',
      signedInUtc: '2026-11-20T06:12:00Z',
      lastActiveUtc: '2026-11-20T06:48:00Z',
      closedUtc: null,
    },
    {
      id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb101',
      fullName: 'Mert Demir',
      role: 'BranchManager',
      client: 'BusinessApp',
      signedInUtc: '2026-11-19T05:55:00Z',
      lastActiveUtc: '2026-11-19T16:03:00Z',
      closedUtc: '2026-11-19T16:05:00Z',
    },
  ],
  nextCursor: null,
  devices: [
    {
      fullName: 'Mert Demir',
      platform: 'iOS',
      appVersion: '1.0.0',
      lastSeenUtc: '2026-11-19T16:03:00Z',
    },
  ],
};

/** Kullanım sekmesi (PMarkaDetayKullanim). */
export const usageFixture: Schemas['AdminBrandUsage'] = {
  weeks: [
    { weekStart: '2026-09-28', appointmentCount: 22, onlineCount: 10 },
    { weekStart: '2026-10-05', appointmentCount: 24, onlineCount: 11 },
    { weekStart: '2026-10-12', appointmentCount: 21, onlineCount: 9 },
    { weekStart: '2026-10-19', appointmentCount: 23, onlineCount: 11 },
    { weekStart: '2026-10-26', appointmentCount: 21, onlineCount: 9 },
    { weekStart: '2026-11-02', appointmentCount: 19, onlineCount: 8 },
    { weekStart: '2026-11-09', appointmentCount: 13, onlineCount: 5 },
    { weekStart: '2026-11-16', appointmentCount: 6, onlineCount: 2 },
  ],
  features: [
    { feature: 'Deposit', inUse: true, configured: true, count: 9 },
    { feature: 'CashRegister', inUse: true, configured: true, count: 61 },
    { feature: 'Packages', inUse: false, configured: true, count: 0 },
    { feature: 'LoyaltyCard', inUse: false, configured: false, count: 0 },
    { feature: 'GiftVouchers', inUse: false, configured: true, count: 0 },
    { feature: 'ProductSales', inUse: false, configured: true, count: 0 },
    { feature: 'BusinessApp', inUse: true, configured: true, count: 2 },
  ],
  undeliveredMessages: {
    attemptedCount: 96,
    undeliveredCount: 17,
    reasons: [
      {
        reason: 'InsufficientCredits',
        channel: 'Sms',
        count: 14,
        lastOccurredUtc: '2026-11-20T09:00:00Z',
      },
      {
        reason: 'InvalidNumber',
        channel: 'Sms',
        count: 2,
        lastOccurredUtc: '2026-11-17T09:00:00Z',
      },
      { reason: 'Undelivered', channel: 'Sms', count: 1, lastOccurredUtc: '2026-11-12T09:00:00Z' },
    ],
  },
};

/** Hiç kullanmamış marka (PMarkaDetayKullanimBos). */
export const emptyUsageFixture: Schemas['AdminBrandUsage'] = {
  weeks: usageFixture.weeks.map((week) => ({ ...week, appointmentCount: 0, onlineCount: 0 })),
  features: usageFixture.features.map((f) => ({
    feature: f.feature,
    inUse: false,
    configured: f.feature !== 'Deposit' && f.feature !== 'LoyaltyCard',
    count: 0,
  })),
  undeliveredMessages: { attemptedCount: 0, undeliveredCount: 0, reasons: [] },
};

export interface FakeApiOptions {
  /** Tarayıcıda yenileme çerezi var mı (sayfa yenilendiğinde oturum sürer mi). Giriş koyar, çıkış siler. */
  signedIn?: boolean;
  session?: AdminSession;
  verify?: 'ok' | 'otp_invalid';
  calls?: Record<string, unknown[]>;
  overview?: Schemas['AdminOverview'];
  /** Uç → hata durumu (ör. '/api/v1/admin/overview' → 403). */
  failures?: Record<string, number>;
  brands?: Schemas['AdminBrandListItem'][];
  /** Marka listesi iki sayfa mı (imleç). */
  paged?: boolean;
  /** Marka detayının değişen alanları. */
  brand?: Partial<Schemas['AdminBrandDetail']>;
  /** Etkinlik sekmesi; imleçli istekte ikinci sayfa. */
  sessions?: Schemas['AdminBrandSessionPage'];
  moreSessions?: Schemas['AdminBrandSessionPage'];
  /** Kullanım sekmesi. */
  usage?: Schemas['AdminBrandUsage'];
  /** Plan değişikliği yanıtı. */
  planError?: 'plan_limit_exceeded' | 'concurrency_conflict';
  statusError?: 'invalid_state_transition' | 'concurrency_conflict';
  /** Onay kuyruğu, bildirim, banka hareketleri, abonelik, denetim ve plan uçları (fake-platform.ts). */
  platform?: PlatformFakeOptions;
  /** Sürüm kuralı uçları (fake-app-versions.ts). */
  appVersions?: AppVersionFakeOptions;
}

function json(status: number, body: unknown): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

const problem = (status: number, code: string, meta: Record<string, unknown> = {}) =>
  json(status, { type: 'about:blank', title: code, status, code, meta });

export function fakeFetch({
  signedIn = true,
  session = sessionFixture(),
  verify = 'ok',
  calls = {},
  overview = overviewFixture,
  failures = {},
  brands = brandsFixture,
  paged = false,
  brand = {},
  sessions = sessionsFixture,
  moreSessions = sessionsFixture,
  usage = usageFixture,
  planError,
  statusError,
  platform = {},
  appVersions = {},
}: FakeApiOptions = {}) {
  return async (request: Request): Promise<Response> => {
    const url = new URL(request.url);
    const path = url.pathname;
    const key = `${request.method} ${path}`;
    if (path.startsWith('/api/v1/admin/auth/') && request.credentials === 'include') {
      (calls[`${key} credentials`] ??= []).push(request.headers.get('X-Requested-With'));
    }
    if (request.method !== 'GET') {
      const ifMatch = request.headers.get('If-Match');
      if (ifMatch !== null) {
        (calls[`${key} If-Match`] ??= []).push(ifMatch);
      }

      (calls[path] ??= []).push(
        await request
          .clone()
          .json()
          .catch(() => null),
      );
    } else {
      (calls[path] ??= []).push(Object.fromEntries(url.searchParams));
    }

    const failure = failures[path];
    if (failure !== undefined) {
      return problem(failure, failure === 403 ? 'forbidden' : 'try_again');
    }

    switch (key) {
      case 'POST /api/v1/admin/auth/otp/request':
        return json(202, {
          otpId: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa001',
          expiresInSeconds: 180,
          resendAfterSeconds: 60,
          phoneMasked: '0532 *** ** 20',
        });
      case 'POST /api/v1/admin/auth/otp/verify':
        if (verify !== 'ok') {
          return problem(422, 'otp_invalid', { attemptsLeft: 4 });
        }

        // Sunucu yenileme çerezini koyar; gövdede yenileme jetonu yok.
        signedIn = true;
        return json(200, { accessToken: 'erisim-1', expiresInSeconds: 900 });
      case 'POST /api/v1/admin/auth/logout':
        // Sunucu yenileme çerezini siler: sonraki yenileme 401.
        signedIn = false;
        return new Response(null, { status: 204 });
      case 'POST /api/v1/admin/auth/refresh':
        return signedIn
          ? json(200, { accessToken: 'erisim-2', expiresInSeconds: 900 })
          : problem(401, 'unauthorized');
      case 'GET /api/v1/admin/session':
        return json(200, session);
      case 'GET /api/v1/admin/overview':
        return json(200, overview);
      case 'GET /api/v1/admin/brands': {
        const q = url.searchParams.get('q')?.toLocaleLowerCase('tr');
        const filter = url.searchParams.get('filter') ?? 'All';
        const items = brands.filter(
          (b) =>
            (!q || b.name.toLocaleLowerCase('tr').includes(q)) &&
            (filter === 'All' ||
              (filter === 'DepositEnabled'
                ? b.depositEnabled
                : filter === 'NeedsAttention'
                  ? (b.attention ?? []).length > 0
                  : b.subscriptionStatus === filter)),
        );
        const second = url.searchParams.get('cursor') === 'sayfa-2';
        const page = paged ? (second ? items.slice(2) : items.slice(0, 2)) : items;
        return json(200, {
          counts: { active: 412, trialing: 64 },
          items: page,
          nextCursor: paged && !second ? 'sayfa-2' : null,
        });
      }
      case `GET /api/v1/admin/brands/${brandId}`:
        return json(200, { ...brandDetailFixture, ...brand });
      case `GET /api/v1/admin/brands/${brandId}/sessions`:
        return json(200, url.searchParams.has('cursor') ? moreSessions : sessions);
      case `GET /api/v1/admin/brands/${brandId}/usage`:
        return json(200, usage);
      case `GET /api/v1/admin/brands/${brandId}/credit-transactions`:
        return json(200, { items: creditTransactions, nextCursor: null });
      case `GET /api/v1/admin/brands/${brandId}/invoices`:
      case `GET /api/v1/admin/brands/${brandId}/payment-notices`:
        return json(200, { items: [], nextCursor: null });
      case `POST /api/v1/admin/brands/${brandId}/credits`:
        return json(201, {
          transaction: {
            id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa304',
            occurredUtc: '2026-11-20T21:31:00Z',
            type: 'Grant',
            credits: 500,
            balanceAfter: 1740,
            note: 'Destek talebi #4821',
          },
          balance: 1740,
        });
      case `POST /api/v1/admin/brands/${brandId}/plan`:
        if (planError === 'plan_limit_exceeded') {
          return problem(409, 'plan_limit_exceeded', { staffCount: 6, staffLimit: 1 });
        }

        if (planError === 'concurrency_conflict') {
          return problem(412, 'concurrency_conflict');
        }

        return json(200, {
          ...brandDetailFixture,
          subscription: {
            ...brandDetailFixture.subscription,
            planCode: 'salon_plus',
            planName: 'Salon Plus',
          },
          version: 'W/"5121"',
        });
      case `POST /api/v1/admin/brands/${brandId}/status`: {
        if (statusError !== undefined) {
          return problem(statusError === 'concurrency_conflict' ? 412 : 409, statusError);
        }

        const { status } = (await request.clone().json()) as { status: string };
        return json(200, {
          ...brandDetailFixture,
          ...(status === 'Suspended' ? suspendedBrandPatch : {}),
          version: 'W/"5122"',
        });
      }
      default: {
        platform.brandsManage = session.permissions.includes('platform.brands.manage');
        const handled =
          (await appVersionRoute(key, url, request, appVersions)) ??
          (await platformRoute(key, url, request, platform));
        return handled ?? problem(404, 'not_found');
      }
    }
  };
}

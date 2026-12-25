import type { Page } from '@playwright/test';
import { api, json, respond } from './support';

// Tasarımdaki veri (platform-paneli/Main, PMarkalar, PMarkaDetay): Prism örnekleri tek satırlık; ekran karşılaştırması
// tasarımla aynı satırlarla yapılır.
export const demoBrandId = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5001';

const attention = (
  brandName: string,
  industryCode: string,
  city: string,
  planName: string,
  patch: Record<string, unknown>,
) => ({
  brandId: `0193a1b2-7c4d-7e8f-9a0b-${String(brandName.length).padStart(12, '0')}`,
  brandName,
  industryCode,
  city,
  planName,
  pastDueDays: null,
  trialDaysLeft: null,
  branchCount: 1,
  ...patch,
});

export async function overviewDemo(page: Page) {
  await respond(page, '/overview', {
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
      attention('Berber Kaan', 'barber', 'Ankara', 'Salon', {
        reason: 'PastDue',
        pastDueDays: 6,
        appointmentsThisMonth: 0,
      }),
      attention('Nail Studio Moda', 'nail', 'İstanbul', 'Salon', {
        reason: 'CreditsDepleted',
        appointmentsThisMonth: 38,
      }),
      attention('Dyt. Ece Arslan', 'dietitian', 'İstanbul', 'Tekil', {
        reason: 'TrialEnding',
        trialDaysLeft: 2,
        appointmentsThisMonth: 12,
      }),
    ],
  });
}

const brand = (
  n: number,
  name: string,
  industryCode: string,
  city: string | null,
  planName: string,
  subscriptionStatus: string,
  patch: { attention?: object[]; [key: string]: unknown } = {},
) => ({
  id: n === 1 ? demoBrandId : `0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f500${String(n)}`,
  name,
  industryCode,
  city,
  brandStatus: 'Active',
  planCode: planName.toLowerCase().replace(' ', '_'),
  planName,
  subscriptionStatus,
  trialDaysLeft: null,
  pastDueDays: null,
  branchCount: 1,
  appointmentsThisMonth: 0,
  creditBalance: 500,
  depositEnabled: false,
  attention: [],
  ...patch,
});

const stalled = {
  reason: 'StalledOnboarding',
  days: 4,
  missingSteps: ['WorkingHours', 'Services'],
};
const nailSigns = [
  { reason: 'CreditsDepleted' },
  { reason: 'AppointmentDrop', recentAppointmentCount: 8, weeklyAppointmentAverage: 20 },
];

const demoBrands = [
  brand(1, 'Kuaför Defne', 'hair_salon', 'İstanbul', 'Salon', 'Trialing', {
    trialDaysLeft: 9,
    branchCount: 2,
    appointmentsThisMonth: 412,
  }),
  brand(2, 'Berber Kaan', 'barber', 'Ankara', 'Salon', 'PastDue', {
    pastDueDays: 6,
    attention: [{ reason: 'PastDue', days: 6 }, { reason: 'Inactive' }],
  }),
  brand(3, 'Nail Studio Moda', 'nail', 'İstanbul', 'Salon', 'Active', {
    appointmentsThisMonth: 38,
    attention: nailSigns,
  }),
  brand(4, 'Spa Moda', 'spa', 'İstanbul', 'Salon Plus', 'Active', {
    branchCount: 3,
    appointmentsThisMonth: 291,
  }),
  brand(5, 'Dyt. Ece Arslan', 'dietitian', 'İstanbul', 'Tekil', 'Trialing', {
    trialDaysLeft: 2,
    appointmentsThisMonth: 12,
    attention: [{ reason: 'TrialEnding', days: 2, hasAppointments: true }],
  }),
  brand(6, 'Saç Atölyesi', 'hair_salon', 'İzmir', 'Salon', 'ReadOnly'),
  brand(7, 'Berber Cem', 'barber', null, 'Salon Plus', 'Trialing', {
    trialDaysLeft: 10,
    attention: [stalled],
  }),
];

/** Markalar; "Dikkat isteyen" süzgecinde yalnız işareti olanlar, ada göre (PMarkalarDikkat). */
export async function brandsDemo(page: Page) {
  const reply = (items: unknown[]) => ({
    counts: { active: 412, trialing: 64 },
    items,
    nextCursor: null,
  });
  await respond(page, '/brands*', reply(demoBrands));
  await respond(
    page,
    '/brands?filter=NeedsAttention*',
    reply(
      demoBrands
        .filter((b) => b.attention.length > 0)
        .sort((a, b) => a.name.localeCompare(b.name, 'tr')),
    ),
  );
}

/** Prism örneği tasarımla aynı; yalnız dördüncü kontör satırı ("Onay ve hatırlatma") eklenir. */
export async function brandDetailDemo(page: Page) {
  // Ekran anı: 20 Kasım 2026 10:00 ("Son giriş: Bugün 09:12").
  await page.clock.setFixedTime('2026-11-20T07:00:00Z');
  await page.route(`${api}/brands/${demoBrandId}`, async (route) => {
    if (route.request().method() !== 'GET') {
      await route.fallback();
      return;
    }

    const response = await route.fetch();
    const detail = (await response.json()) as { recentCreditTransactions: unknown[] };
    const [first, second, third] = detail.recentCreditTransactions;
    await route.fulfill({
      response,
      json: {
        ...detail,
        recentCreditTransactions: [
          first,
          second,
          {
            id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa305',
            occurredUtc: '2026-11-17T06:00:00Z',
            type: 'Usage',
            credits: -52,
            balanceAfter: 286,
            note: null,
          },
          third,
        ],
      },
    });
  });
}

/**
 * Askıya alma ve yeniden açma (Dilim 13): açık markada etki sayıları, "Askıya al" sonrası PMarkaDetayAskida verisi. Ekran anı
 * 25 Kasım 2026 ("5 gündür askıda"). Durum isteği gövdesi döndürülen listeye yazılır.
 */
export async function brandStatusDemo(page: Page, initial: 'Active' | 'Suspended') {
  await brandDetailDemo(page);
  await page.clock.setFixedTime('2026-11-25T07:00:00Z');
  const requests: unknown[] = [];
  let status: string = initial;
  let base: object = {};
  const detail = () => {
    return {
      ...base,
      brandStatus: status,
      hasBrandEmail: true,
      suspensionImpact: { upcomingAppointmentCount: 18, pendingAppointmentCount: 3 },
      suspension:
        status === 'Suspended'
          ? {
              suspendedUtc: '2026-11-20T11:10:00Z',
              suspendedByName: 'Kerem Öz',
              noticeGiven: true,
              messageToBrand:
                'Kaporası alınan randevuların verilmediğine dair şikâyetler aldık. Görüşmek için bize yazın.',
              reason: 'Üç müşteri şikâyeti; 18 Kasım’da telefonla uyarıldı.',
              unmarkedAppointmentCount: 4,
            }
          : null,
    };
  };
  await page.route(`${api}/brands/${demoBrandId}`, async (route) => {
    if (route.request().method() === 'GET') {
      base = (await (await route.fetch()).json()) as object;
      await route.fulfill(json(detail()));
    } else {
      await route.fallback();
    }
  });
  await page.route(`${api}/brands/${demoBrandId}/status`, async (route) => {
    if (route.request().method() !== 'POST') {
      await route.fallback();
      return;
    }

    const request = route.request().postDataJSON() as { status: string };
    requests.push(request);
    status = request.status;
    await route.fulfill(json(detail()));
  });
  return requests;
}

/** Kurulumu bitmemiş marka (PMarkaDetayKurulum). */
export async function newBrandDemo(page: Page) {
  await page.route(`${api}/brands/${demoBrandId}`, async (route) => {
    const response = await route.fetch();
    const detail = (await response.json()) as { subscription: object };
    await route.fulfill({
      response,
      json: {
        ...detail,
        name: 'Berber Cem',
        industryCode: 'barber',
        city: null,
        brandStatus: 'Onboarding',
        createdUtc: '2026-11-16T19:35:00Z',
        bookingUrl: 'https://omvila.com.tr/berber-cem',
        owner: { fullName: 'Cem Arı', phoneMasked: '0555 *** ** 14' },
        branches: [{ id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01', name: 'Merkez' }],
        activeStaffCount: 1,
        customerCount: 0,
        googleCalendarConnectedStaffCount: 0,
        subscription: {
          ...detail.subscription,
          planName: 'Salon Plus',
          paymentMethod: null,
          trialDaysLeft: 10,
          transferCode: 'ABN-BC-2208',
          pendingNoticeId: null,
          pendingNoticeNotifiedUtc: null,
        },
        credits: { balance: 200, estimatedDaysLeft: null },
        appointmentsThisMonth: { count: 0, onlinePercent: null },
        recentCreditTransactions: [
          {
            id: '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fa306',
            occurredUtc: '2026-11-16T19:35:00Z',
            type: 'TrialGift',
            credits: 200,
            balanceAfter: 200,
            note: null,
          },
        ],
        onboarding: {
          checklist: {
            completedCount: 1,
            totalCount: 5,
            steps: ['BusinessCreated', 'WorkingHours', 'Services', 'Staff', 'ShareBookingLink'].map(
              (key, index) => ({ key, done: index === 0 }),
            ),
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
        lastSignIn: { signedInUtc: '2026-11-16T19:36:00Z', fullName: 'Cem Arı' },
        attention: [stalled],
      },
    });
  });
}

const session = (
  n: number,
  fullName: string,
  role: string,
  client: string,
  signedInUtc: string,
  lastActiveUtc: string,
  closedUtc: string | null,
) => ({
  id: `0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb10${String(n)}`,
  fullName,
  role,
  client,
  signedInUtc: `2026-11-${signedInUtc}:00Z`,
  lastActiveUtc: `2026-11-${lastActiveUtc}:00Z`,
  closedUtc: closedUtc ? `2026-11-${closedUtc}:00Z` : null,
});

/** Etkinlik sekmesi (PMarkaDetayEtkinlik): altı giriş, iki cihaz. */
export async function sessionsDemo(page: Page) {
  await respond(page, `/brands/${demoBrandId}/sessions*`, {
    items: [
      session(6, 'Defne Kaya', 'Owner', 'Web', '20T06:12', '20T06:48', null),
      session(5, 'Mert Demir', 'BranchManager', 'Web', '19T05:55', '19T16:03', '19T16:03'),
      session(4, 'Zeynep Aksoy', 'Staff', 'BusinessApp', '14T07:20', '20T05:41', null),
      session(3, 'Defne Kaya', 'Owner', 'BusinessApp', '12T18:07', '19T19:15', null),
      session(2, 'Mert Demir', 'BranchManager', 'Web', '12T05:49', '12T15:30', '12T15:32'),
      session(1, 'Defne Kaya', 'Owner', 'Web', '11T07:24', '11T09:06', '11T09:06'),
    ],
    nextCursor: null,
    devices: [
      {
        fullName: 'Defne Kaya',
        platform: 'iOS',
        appVersion: '1.0.0',
        lastSeenUtc: '2026-11-19T19:15:00Z',
      },
      {
        fullName: 'Zeynep Aksoy',
        platform: 'Android',
        appVersion: '1.0.0',
        lastSeenUtc: '2026-11-20T05:41:00Z',
      },
    ],
  });
}

export async function noSessionsDemo(page: Page) {
  await page.route(`${api}/brands/${demoBrandId}`, async (route) => {
    const response = await route.fetch();
    await route.fulfill({
      response,
      json: {
        ...((await response.json()) as object),
        lastSignIn: { signedInUtc: '2026-10-14T09:00:00Z', fullName: 'Defne Kaya' },
        attention: [{ reason: 'PastDue', days: 6 }, { reason: 'Inactive' }],
      },
    });
  });
  await respond(page, `/brands/${demoBrandId}/sessions*`, {
    items: [],
    nextCursor: null,
    devices: [],
  });
}

/** Kullanım sekmesi (PMarkaDetayKullanim): Prism'in kullanım örneği tasarımla aynı; marka alanları ve şerit eklenir. */
export async function usageDemo(page: Page) {
  await page.route(`${api}/brands/${demoBrandId}`, async (route) => {
    const response = await route.fetch();
    const detail = (await response.json()) as { branches: unknown[] };
    await route.fulfill({
      response,
      json: {
        ...detail,
        name: 'Nail Studio Moda',
        industryCode: 'beauty',
        createdUtc: '2026-09-02T08:00:00Z',
        branches: detail.branches.slice(0, 1),
        attention: nailSigns,
      },
    });
  });
}

const featureKeys = [
  'Deposit',
  'CashRegister',
  'Packages',
  'LoyaltyCard',
  'GiftVouchers',
  'ProductSales',
  'BusinessApp',
];

/** Kullanım boş hâli (PMarkaDetayKullanimBos). */
export async function emptyUsageDemo(page: Page) {
  await newBrandDemo(page);
  await respond(page, `/brands/${demoBrandId}/usage`, {
    weeks: ['09-28', '10-05', '10-12', '10-19', '10-26', '11-02', '11-09', '11-16'].map((day) => ({
      weekStart: `2026-${day}`,
      appointmentCount: 0,
      onlineCount: 0,
    })),
    features: featureKeys.map((feature) => ({
      feature,
      inUse: false,
      configured: feature !== 'Deposit' && feature !== 'LoyaltyCard',
      count: 0,
    })),
    undeliveredMessages: { attemptedCount: 0, undeliveredCount: 0, reasons: [] },
  });
}

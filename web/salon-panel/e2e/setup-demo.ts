import type { Page } from '@playwright/test';
import { ownerSessionPatch } from './access-demo';
import { calendarDemo, demoCalendar } from './calendar-demo';
import { sessionAs, signedOut } from './support';

// Dilim 1 ekranları (salon-paneli/Giris, GirisKod, KayitKurulum, GenelBakisBos, TakvimBos) için tasarımdaki hâller.
// Prism'in örnekleri bu hâllere uymuyor (kurulum listesinde tek adım, deneme bitişi 2019, genel bakışta dolu gün),
// yanıtları test verir. Kurgusal kişiler.
const corsJson = (body: unknown) => ({
  status: 200,
  contentType: 'application/json',
  headers: {
    'Access-Control-Allow-Origin': 'http://localhost:5180',
    'Access-Control-Allow-Credentials': 'true',
  },
  body: JSON.stringify(body),
});

async function fulfillGet(page: Page, pattern: RegExp, body: (url: URL) => unknown) {
  await page.route(pattern, (route) =>
    route.request().method() === 'GET'
      ? route.fulfill(corsJson(body(new URL(route.request().url()))))
      : route.fallback(),
  );
}

/** Denemenin 14 günü kalmış (sabit saat 25 Kasım; deneme 9 Aralık'ta biter, deneme şeridi görünmez). */
const trialing = (session: Record<string, unknown>) => ({
  ...(session.subscription as Record<string, unknown>),
  status: 'Trialing',
  trialEndsOn: '2026-12-09',
  pastDueSince: null,
  readOnlyOn: null,
});

const stepKeys = ['BusinessCreated', 'WorkingHours', 'Services', 'Staff', 'ShareBookingLink'];

/** Kurulum listesi: ilk `done` adım tamam. */
async function onboarding(page: Page, done: number) {
  await fulfillGet(page, /\/api\/v1\/manage\/onboarding$/, () => ({
    completedCount: done,
    totalCount: stepKeys.length,
    steps: stepKeys.map((key, index) => ({ key, done: index < done })),
  }));
}

/** Giris, GirisKod: oturum yok; kod isteği tasarımdaki maskeli numara ve kalan süreyle döner. */
export async function loginDemo(page: Page) {
  await signedOut(page);
  await page.route(/\/api\/v1\/manage\/auth\/otp\/request$/, (route) =>
    route.request().method() === 'POST'
      ? route.fulfill(
          corsJson({
            otpId: '0193a8f0-0000-7000-8000-0000000000a1',
            expiresInSeconds: 180,
            resendAfterSeconds: 42,
            phoneMasked: '0532 *** ** 05',
          }),
        )
      : route.fallback(),
  );
}

/**
 * KayitKurulum: yeni kurulan marka (Prism oturumu Onboarding), beş adımdan biri tamam, denemenin 14 günü kalmış.
 */
export async function onboardingDemo(page: Page, now: string) {
  await page.clock.setFixedTime(now);
  await sessionAs(page, (session) => ({
    ...ownerSessionPatch,
    subscription: trialing(session),
  }));
  await onboarding(page, 1);
}

/**
 * GenelBakisBos: kurulumu biten (Active) ve denemedeki marka, bugün randevu ve onay bekleyen talep yok; genel bakış bağlantı
 * paylaşma kartını gösterir. Saat sabah (tasarımdaki "Günaydın").
 */
export async function firstWeekDemo(page: Page, now: string) {
  await page.clock.setFixedTime(now);
  await sessionAs(page, (session) => ({
    ...ownerSessionPatch,
    brand: { ...(session.brand as Record<string, unknown>), status: 'Active' },
    subscription: trialing(session),
  }));
  await onboarding(page, stepKeys.length);
  await fulfillGet(page, /\/api\/v1\/manage\/calendar\?/, (url) => ({
    ...demoCalendar(url),
    appointments: [],
  }));
  await fulfillGet(page, /\/api\/v1\/manage\/approval-queue/, () => ({
    generatedUtc: '2026-11-25T06:30:00Z',
    totalCount: 0,
    earliestHoldExpiresUtc: null,
    items: [],
  }));
}

/**
 * TakvimBos: verilen gün kapalı değil ama şubede ve personelde çalışma saati yok, randevu yok (Pazartesi; tasarımdaki
 * "Pazartesi kapalısınız"). Diğer günler takvim demosundan.
 */
export async function emptyDayDemo(page: Page, date: string) {
  await calendarDemo(page);
  await fulfillGet(page, /\/api\/v1\/manage\/calendar\?/, (url) => {
    const view = demoCalendar(url);
    return {
      ...view,
      days: view.days.map((day) =>
        day.date === date
          ? {
              ...day,
              branchIntervals: [],
              staffHours: day.staffHours.map((s) => ({ ...s, intervals: [] })),
            }
          : day,
      ),
      // Randevular 09:00 İstanbul'dan sonra: UTC tarihi yerel tarihle aynı.
      appointments: view.appointments.filter((a) => !a.startUtc.startsWith(date)),
    };
  });
}

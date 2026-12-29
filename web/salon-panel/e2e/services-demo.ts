import type { Page, Route } from '@playwright/test';
import { ownStaffId, staffDemo } from './access-demo';
import { demoNow } from './calendar-demo';

// Hizmetler (salon-paneli/Hizmetler) için tasarımdaki veri: dört kategori, Saç kategorisinde altı hizmet. Prism
// örneğinde hizmetin kategorisi listedeki kategoriyle eşleşmediği için ekran boş kategori gösteriyordu. Personel
// staffDemo'daki dört kişidir. Tasarımdaki "[FİYAT]" yer tutucusu yerine örnek tutar (AGENTS.md: yer tutucu yok).
const corsJson = (body: unknown) => ({
  status: 200,
  contentType: 'application/json',
  headers: {
    'Access-Control-Allow-Origin': 'http://localhost:5180',
    'Access-Control-Allow-Credentials': 'true',
  },
  body: JSON.stringify(body),
});

const mert = '0193a8f0-0000-7000-8000-0000000000c2';
const zeynep = '0193a8f0-0000-7000-8000-0000000000c4';
const can = '0193a8f0-0000-7000-8000-0000000000c3';
const category = (n: number) => `0193a8f0-0000-7000-8000-0000000001a${String(n)}`;

const categories = [
  ['Saç', 9],
  ['Renk', 6],
  ['Bakım', 5],
  ['Tırnak', 4],
].map(([name, serviceCount], index) => ({
  id: category(index + 1),
  name,
  sortOrder: index,
  isActive: true,
  serviceCount,
}));

const lira = (value: number) => ({ amountMinor: value * 100, currency: 'TRY' });
const services = (
  [
    ['Saç kesimi', null, 45, 450, 'Fixed', [ownStaffId, mert, can], { mode: 'Inherit' }, true],
    [
      'Fön',
      'Kısa ve orta saç',
      30,
      250,
      'Fixed',
      [ownStaffId, zeynep, mert],
      { mode: 'Inherit' },
      true,
    ],
    [
      'Saç bakımı',
      'Keratin maske',
      40,
      600,
      'Fixed',
      [ownStaffId, zeynep],
      { mode: 'Inherit' },
      true,
    ],
    [
      'Keratin',
      'Uzunluğa göre',
      90,
      1800,
      'StartingFrom',
      [ownStaffId],
      { mode: 'Always', amount: lira(300) },
      true,
    ],
    ['Sakal ve kesim', null, 60, 550, 'Fixed', [mert], { mode: 'Inherit' }, true],
    [
      'Gelin saçı',
      'Prova dahil',
      180,
      4500,
      'Fixed',
      [ownStaffId],
      { mode: 'Always', percent: 30 },
      false,
    ],
  ] as const
).map(
  (
    [name, description, durationMinutes, price, priceDisplay, staffIds, deposit, isOnlineBookable],
    index,
  ) => ({
    id: `0193a8f0-0000-7000-8000-0000000002a${String(index + 1)}`,
    categoryId: category(1),
    name,
    description,
    durationMinutes,
    price: lira(price),
    priceDisplay,
    isBranchPrice: true,
    bufferBeforeMinutes: 0,
    bufferAfterMinutes: 0,
    deposit,
    requiresApproval: null,
    minNoticeMinutes: null,
    maxAdvanceDays: null,
    resourceTypeId: null,
    isOnlineBookable,
    isActive: true,
    sortOrder: index,
    stages: [],
    staffIds,
    version: '1',
  }),
);

// HizmetlerPasif: iki pasif hizmet.
const inactiveServices = services.slice(0, 2).map((service, index) => ({
  ...service,
  id: `0193a8f0-0000-7000-8000-0000000002b${String(index + 1)}`,
  isActive: false,
  ...(index === 0
    ? { name: 'Perma', description: 'Kısa ve orta saç', durationMinutes: 120, price: lira(1400) }
    : {
        name: 'Kaş laminasyonu',
        description: null,
        categoryId: category(3),
        durationMinutes: 45,
        price: lira(700),
      }),
}));

/** Pasifleştirme penceresi: Fön'ün genel kaydı; yazma 409 service_in_use döner (HizmetPasifEngel). */
export async function serviceInUseDemo(page: Page) {
  await servicesDemo(page, { inactive: true, depositAvailable: true });
  await page.route(/\/api\/v1\/manage\/services\/[0-9a-f-]+$/, async (route) => {
    const id = new URL(route.request().url()).pathname.split('/').at(-1);
    if (route.request().method() === 'GET') {
      await route.fulfill(corsJson(services.find((s) => s.id === id)));
      return;
    }

    if (route.request().method() !== 'PUT') {
      await route.fallback();
      return;
    }

    await route.fulfill({
      ...corsJson({
        type: 'about:blank',
        title: 'Hizmet kullanımda',
        status: 409,
        code: 'service_in_use',
        meta: {
          packageNames: ['Fön paketi'],
          remainingSessions: 7,
          customerCount: 3,
          isLoyaltyReward: true,
          unusedRewardCount: 0,
        },
      }),
      status: 409,
    });
  });
}

/**
 * Personel'deki "Verdiği hizmetler" (salon-paneli/Personel): Saç kesimi, Fön, Keratin (75 dk özel süre, +200 ₺) ve
 * Gelin saçı; hizmetler yukarıdaki katalogdan.
 */
const serviceId = (name: string) => services.find((s) => s.name === name)?.id ?? '';
const staffServices = [
  { serviceId: serviceId('Saç kesimi'), durationOverrideMinutes: null, surcharge: null },
  { serviceId: serviceId('Fön'), durationOverrideMinutes: null, surcharge: null },
  { serviceId: serviceId('Keratin'), durationOverrideMinutes: 75, surcharge: lira(200) },
  { serviceId: serviceId('Gelin saçı'), durationOverrideMinutes: null, surcharge: null },
].map((assignment) => ({ ...assignment, commissionPercentOverride: null }));

// HizmetlerBos: kuaför sektörünün hazır listesi (18 hizmet; tasarımdaki "Kesim, fön, boya, röfle… 18 hizmet").
const templates = (
  [
    ['Saç', 'Saç kesimi', 45],
    ['Saç', 'Fön', 30],
    ['Saç', 'Maşa', 45],
    ['Saç', 'Topuz', 60],
    ['Saç', 'Gelin saçı', 180],
    ['Saç', 'Çocuk saç kesimi', 30],
    ['Renk', 'Dip boya', 90],
    ['Renk', 'Tüm boya', 120],
    ['Renk', 'Röfle', 150],
    ['Renk', 'Balyaj', 180],
    ['Renk', 'Ombre', 180],
    ['Bakım', 'Keratin', 90],
    ['Bakım', 'Saç bakımı', 40],
    ['Bakım', 'Kaş ve kirpik', 30],
    ['Bakım', 'Cilt bakımı', 60],
    ['Tırnak', 'Manikür', 45],
    ['Tırnak', 'Pedikür', 60],
    ['Tırnak', 'Kalıcı oje', 60],
  ] as const
).map(([categoryName, name, defaultDurationMinutes], index) => ({
  id: `0193a8f0-0000-7000-8000-0000000003${String(index).padStart(2, '0')}`,
  categoryName,
  name,
  defaultDurationMinutes,
}));

const get = (body: unknown) => (route: Route) =>
  route.request().method() === 'GET' ? route.fulfill(corsJson(body)) : route.fallback();

/** Personel (dolu hâl, PersonelGoogle): staffDemo, hizmet kataloğu ve seçili kişinin verdiği hizmetler. */
export async function staffServicesDemo(page: Page) {
  await staffDemo(page, staffServices);
  await page.route(/\/api\/v1\/manage\/services(\?.*)?$/, get({ items: services }));
}

/**
 * Hizmetler: tam yetkili sahip, dört personel, tasarımdaki kategori ve hizmetler; saat sabit. `empty`: hizmet ve
 * kategori yok, marka kuaför (HizmetlerBos). `depositAvailable`: kapora IBAN'ı tanımlı (HizmetEkle'de kapora alanları
 * açık). `inactive`: Perma ve Kaş laminasyonu pasif (HizmetlerPasif).
 */
export async function servicesDemo(
  page: Page,
  options: { empty?: boolean; depositAvailable?: boolean; inactive?: boolean } = {},
) {
  await page.clock.setFixedTime(demoNow);
  await staffDemo(page);
  await page.route(
    /\/api\/v1\/manage\/service-categories(\?.*)?$/,
    get({ items: options.empty ? [] : categories }),
  );
  await page.route(
    /\/api\/v1\/manage\/services(\?.*)?$/,
    get({
      items: options.empty ? [] : options.inactive ? [...services, ...inactiveServices] : services,
    }),
  );
  if (options.empty) {
    await page.route(/\/api\/v1\/manage\/brand$/, async (route) => {
      if (route.request().method() !== 'GET') {
        await route.fallback();
        return;
      }

      const response = await route.fetch();
      const brand = (await response.json()) as Record<string, unknown>;
      await route.fulfill(corsJson({ ...brand, industryCode: 'hair_salon' }));
    });
    await page.route(
      /\/api\/v1\/manage\/industries\/hair_salon\/service-templates$/,
      get({ items: templates }),
    );
  }

  if (options.depositAvailable !== undefined) {
    await page.route(/\/api\/v1\/manage\/brand\/settings$/, async (route) => {
      if (route.request().method() !== 'GET') {
        await route.fallback();
        return;
      }

      const response = await route.fetch();
      const settings = (await response.json()) as Record<string, unknown>;
      await route.fulfill(corsJson({ ...settings, depositAvailable: options.depositAvailable }));
    });
  }
}

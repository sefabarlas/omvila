import type { Page } from '@playwright/test';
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

/** Hizmetler: tam yetkili sahip, dört personel, tasarımdaki kategori ve hizmetler; saat sabit. */
export async function servicesDemo(page: Page) {
  await page.clock.setFixedTime(demoNow);
  await staffDemo(page);
  await page.route(/\/api\/v1\/manage\/service-categories(\?.*)?$/, (route) =>
    route.request().method() === 'GET'
      ? route.fulfill(corsJson({ items: categories }))
      : route.fallback(),
  );
  await page.route(/\/api\/v1\/manage\/services(\?.*)?$/, (route) =>
    route.request().method() === 'GET'
      ? route.fulfill(corsJson({ items: services }))
      : route.fallback(),
  );
}

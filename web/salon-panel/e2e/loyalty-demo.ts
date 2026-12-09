import type { Page } from '@playwright/test';

// Sadakat kartı (salon-paneli/MusteriKarti bloğu, SadakatDuzelt, OdemeAlHediye) tasarım verisi: hedef 10, 7 damga, bir Fön
// hakkı. Hakkın hizmeti cash-demo'daki Selin Öztürk randevusunun Fön kalemiyle aynıdır. Kurgusal kişiler.
const cors = {
  'Access-Control-Allow-Origin': 'http://localhost:5180',
  'Access-Control-Allow-Credentials': 'true',
};
const json = (body: unknown) => ({
  status: 200,
  contentType: 'application/json',
  headers: cors,
  body: JSON.stringify(body),
});
const fon = '0193a8f0-0000-7000-8000-0000000000e2';

const card = {
  program: { stampTarget: 10, rewardServiceName: 'Fön' },
  stampCount: 7,
  remainingToReward: 3,
  rewards: [
    {
      id: '0193a8f0-0000-7000-8000-00000000c601',
      serviceId: fon,
      serviceName: 'Fön',
      earnedUtc: '2026-11-21T11:30:00Z',
      expiresOn: null,
    },
  ],
};

const program = {
  configured: true,
  isEnabled: true,
  stampTarget: 10,
  stampTargetMin: 2,
  stampTargetMax: 50,
  rewardService: { id: fon, name: 'Fön' },
  eligibleScope: 'AllServices',
  eligibleServiceIds: [],
  rewardValidityDays: null,
  version: 'W/"7001"',
};

/** Müşteri kartı ve kural yanıtları (yalnız GET; düzeltme ekranı kaydetmeden çekilir). */
export async function loyaltyDemo(page: Page) {
  await page.route(/\/api\/v1\/manage\/customers\/[^/]+\/loyalty-card$/, (route) =>
    route.request().method() === 'OPTIONS' ? route.fallback() : route.fulfill(json(card)),
  );
  await page.route(/\/api\/v1\/manage\/brand\/loyalty-program$/, (route) =>
    route.request().method() === 'OPTIONS' ? route.fallback() : route.fulfill(json(program)),
  );
}

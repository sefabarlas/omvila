// Rezervasyon sayfası yük testi (k6). README'deki ortamda çalışır; test sunucusuna veya canlıya karşı çalıştırmayın.
//   gezinme:   müşteri akışı (marka → katalog → gün şeridi → bir günün saatleri), artan istek hızı
//   ayni_saat: jetonlu N müşteri aynı saate aynı anda randevu ister; tam bir randevu oluşmalı, kalanı 409 slot_taken
// Kullanım: k6 run scripts/yuk-testi/rezervasyon.js   (API_URL, BRAND_SLUG, HIZ, SURE ile ayarlanır)
import http from 'k6/http';
import { check, fail } from 'k6';
import { Counter } from 'k6/metrics';
import { SharedArray } from 'k6/data';
import exec from 'k6/execution';

const API = __ENV.API_URL || 'http://localhost:5090';
const SLUG = __ENV.BRAND_SLUG || 'kuafor-defne';
const HIZ = Number(__ENV.HIZ || 50); // gezinme: saniyede yeni müşteri (tepe)
const SURE = __ENV.SURE || '2m'; // gezinme: tepe hızda kalma süresi
// SENARYO=gezinme yalnız okuma akışını çalıştırır (jeton gerekmez, randevu yazılmaz).
const SENARYO = __ENV.SENARYO || 'hepsi';
const tokens = new SharedArray('jetonlar', () =>
  SENARYO === 'gezinme' ? [] : JSON.parse(open('./jetonlar.json')),
);

const created = new Counter('randevu_olustu');
const slotTaken = new Counter('randevu_slot_taken');
const otherStatus = new Counter('randevu_beklenmeyen');

const json = { headers: { 'Content-Type': 'application/json', 'X-Client': 'booking-page' } };

const scenarios = {
  gezinme: {
    executor: 'ramping-arrival-rate',
    exec: 'gezinme',
    startRate: 1,
    timeUnit: '1s',
    preAllocatedVUs: 50,
    maxVUs: 400,
    stages: [
      { duration: '30s', target: HIZ },
      { duration: SURE, target: HIZ },
      { duration: '15s', target: 0 },
    ],
  },
  ayni_saat: {
    executor: 'per-vu-iterations',
    exec: 'ayniSaat',
    vus: tokens.length,
    iterations: 1,
    startTime: '45s', // gezinme tepe hıza çıkarken
    maxDuration: '30s',
  },
};
if (SENARYO === 'gezinme') delete scenarios.ayni_saat;

export const options = {
  scenarios,
  thresholds: {
    'http_req_failed{senaryo:gezinme}': ['rate<0.01'],
    'http_req_duration{adim:katalog}': ['p(95)<300'],
    'http_req_duration{adim:gunler}': ['p(95)<800'],
    'http_req_duration{adim:saatler}': ['p(95)<500'],
    ...(SENARYO === 'gezinme'
      ? {}
      : { randevu_olustu: ['count==1'], randevu_beklenmeyen: ['count==0'] }),
  },
};

function day(offset) {
  const d = new Date(Date.now() + offset * 86400000);
  return d.toISOString().slice(0, 10);
}

export function setup() {
  const brand = http.get(`${API}/api/v1/public/brands/${SLUG}`).json();
  const branchId = brand.branches[0].id;
  const catalog = http.get(`${API}/api/v1/public/branches/${branchId}/catalog`).json();
  const services = catalog.services.map((s) => s.id);
  if (SENARYO === 'gezinme') return { branchId, services, privacy: brand.privacyNoticeVersion };
  // Çakışma senaryosu: 2–14 gün sonrasında ilk hizmet için boş saati olan ilk personelin ilk saati.
  let target = null;
  let startUtc = null;
  for (let d = 2; d <= 14 && !startUtc; d++) {
    for (const staff of catalog.staff) {
      const t = { serviceId: services[0], staffId: staff.id };
      const res = http
        .post(
          `${API}/api/v1/public/branches/${branchId}/availability/slots`,
          JSON.stringify({ items: [t], date: day(d) }),
          json,
        )
        .json();
      if (res.slots && res.slots.length > 0) {
        target = t;
        startUtc = res.slots[0].startUtc;
        break;
      }
    }
  }
  if (!startUtc) fail('Çakışma senaryosu için boş saat yok');
  return { branchId, services, target, startUtc, privacy: brand.privacyNoticeVersion };
}

export function gezinme(data) {
  const tags = { senaryo: 'gezinme' };
  const service = data.services[Math.floor(Math.random() * data.services.length)];
  const items = [{ serviceId: service }];
  const r1 = http.get(`${API}/api/v1/public/brands/${SLUG}`, { tags: { ...tags, adim: 'marka' } });
  const r2 = http.get(`${API}/api/v1/public/branches/${data.branchId}/catalog`, {
    tags: { ...tags, adim: 'katalog' },
  });
  const r3 = http.post(
    `${API}/api/v1/public/branches/${data.branchId}/availability/days`,
    JSON.stringify({ items, from: day(0), to: day(13) }),
    { ...json, tags: { ...tags, adim: 'gunler' } },
  );
  const r4 = http.post(
    `${API}/api/v1/public/branches/${data.branchId}/availability/slots`,
    JSON.stringify({ items, date: day(1 + Math.floor(Math.random() * 10)) }),
    { ...json, tags: { ...tags, adim: 'saatler' } },
  );
  check(r1, { 'marka 200': (r) => r.status === 200 });
  check(r2, { 'katalog 200': (r) => r.status === 200 });
  check(r3, { 'günler 200': (r) => r.status === 200 });
  check(r4, { 'saatler 200': (r) => r.status === 200 });
}

export function ayniSaat(data) {
  // VU numarası senaryolar arasında ortaktır; jeton senaryo içi sırayla seçilir.
  const n = exec.scenario.iterationInTest;
  const token = tokens[n];
  const body = {
    items: [data.target],
    startUtc: data.startUtc,
    fullName: `Yük Testi ${n + 1}`,
    privacyNoticeAcknowledged: true,
    privacyNoticeVersion: data.privacy,
  };
  const r = http.post(
    `${API}/api/v1/public/branches/${data.branchId}/appointments`,
    JSON.stringify(body),
    {
      headers: { ...json.headers, Authorization: `Bearer ${token}`, 'Idempotency-Key': uuid() },
      tags: { senaryo: 'ayni_saat', adim: 'olustur' },
    },
  );
  if (r.status === 201) created.add(1);
  else if (r.status === 409 && r.json('code') === 'slot_taken') slotTaken.add(1);
  else {
    otherStatus.add(1);
    console.error(`beklenmeyen yanıt ${r.status} ${r.body && r.body.slice(0, 200)}`);
  }
}

function uuid() {
  const h = '0123456789abcdef';
  let s = '';
  for (let i = 0; i < 32; i++) s += h[Math.floor(Math.random() * 16)];
  return `${s.slice(0, 8)}-${s.slice(8, 12)}-4${s.slice(13, 16)}-a${s.slice(17, 20)}-${s.slice(20)}`;
}

import { expect, test } from '@playwright/test';
import { overviewDemo } from './calendar-demo';

// Dilim 7 (tekrar randevu listesi) panel akışı; kabul kriterleri 9 ve 10: Genel bakış › Dikkat isteyenler'de "N müşterinin
// tekrar zamanı geldi" → "Listeyi aç" çipi seçili Müşteriler'i açar → "Arandı" müşteriyi listeden düşürür, Genel bakış
// satırı sayıyı günceller. Arandı'nın 14 günlük süresi ve sıralama API entegrasyon testlerinde (RebookDueTests).
// Saat takvim demosundaki gibi Çarşamba 25 Kasım 2026 12:10 İstanbul.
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

const row = (n: number, fullName: string, overdueDays: number) => ({
  id: `0193a8f0-0000-7000-8000-00000000d00${String(n)}`,
  fullName,
  phone: `+90541607331${String(n)}`,
  visitCount: 5 + n,
  lastVisitOn: '2026-09-02',
  usualIntervalDays: 42,
  overdueDays,
  lastServiceNames: ['Dip boya'],
  lastStaffNames: ['Can Yücel'],
});

test('Genel bakıştan tekrar zamanı listesine; Arandı müşteriyi düşürür', async ({ page }) => {
  await overviewDemo(page);
  const due = [row(1, 'Burcu Aydın', 42), row(2, 'Seda Yıldız', 22), row(3, 'Oya Tekin', 14)];
  const called: string[] = [];
  await page.route(/\/api\/v1\/manage\/customers\/rebook-due(\?.*)?$/, async (route) => {
    if (route.request().method() === 'OPTIONS') {
      await route.fallback();
      return;
    }

    const limit = Number(new URL(route.request().url()).searchParams.get('limit') ?? '50');
    await route.fulfill(json({ items: due.slice(0, limit), nextCursor: null, total: due.length }));
  });
  await page.route(/\/api\/v1\/manage\/customers\/[^/]+\/rebook-call$/, async (route) => {
    if (route.request().method() !== 'POST') {
      await route.fallback();
      return;
    }

    const id = new URL(route.request().url()).pathname.split('/')[5] ?? '';
    called.push(id);
    due.splice(
      due.findIndex((item) => item.id === id),
      1,
    );
    await route.fulfill({ status: 204, headers: cors });
  });

  await page.goto('/');
  const attention = page.getByRole('region', { name: 'Dikkat isteyenler' });
  await expect(attention.getByText('3 müşterinin tekrar zamanı geldi')).toBeVisible();
  await expect(
    attention.getByText('Burcu Aydın, Seda Yıldız ve 1 kişi daha · olağan aralıklarını geçtiler'),
  ).toBeVisible();

  await attention.getByRole('button', { name: 'Listeyi aç' }).click();
  await expect(page).toHaveURL(/\/musteriler\?filtre=tekrar-zamani$/);
  await expect(page.getByLabel('Tekrar zamanı')).toBeChecked();
  const table = page.getByRole('table', { name: 'Tekrar zamanı gelen müşteriler' });
  await expect(table.getByText('Seda Yıldız')).toBeVisible();
  await expect(page.getByText('3 müşteri · gecikmeye göre sıralı')).toBeVisible();

  await page.getByRole('button', { name: 'Arandı, Seda Yıldız' }).click();
  await expect(page.getByText('Seda Yıldız arandı olarak işaretlendi.')).toBeVisible();
  await expect(table.getByText('Seda Yıldız')).toHaveCount(0);
  await expect(page.getByText('2 müşteri · gecikmeye göre sıralı')).toBeVisible();
  expect(called).toEqual(['0193a8f0-0000-7000-8000-00000000d002']);

  await page.getByRole('link', { name: 'Genel bakış' }).click();
  await expect(attention.getByText('2 müşterinin tekrar zamanı geldi')).toBeVisible();
  await expect(
    attention.getByText('Burcu Aydın, Oya Tekin · olağan aralıklarını geçtiler'),
  ).toBeVisible();
});

import { expect, test } from '@playwright/test';
import { checkoutDemo } from './cash-demo';
import { giftVoucherRoutes, giftVouchersDemo } from './gift-vouchers-demo';

// Dilim 9 KK1–KK4 ve KK9, panel tarafı: Kasa › Hediye çekleri'nden çek sat (Kart) → kod gösterilir ve listede
// görünür; ayrıntıdan çeki iptal et; Tamamla ve ödeme al'da kodla çek bulunur ve tutar önerilir. Uçlar
// giftVouchersDemo'da durumlu (Prism durumsuz).
test('çek sat → listede görünür → ayrıntıdan iptal et (KK1, KK2, KK9)', async ({ page }) => {
  await giftVouchersDemo(page);
  await page.goto('/kasa');
  await page.getByRole('button', { name: 'Hediye çekleri' }).click();
  await expect(page.getByRole('heading', { level: 1, name: 'Hediye çekleri' })).toBeVisible();

  await page.getByRole('button', { name: 'Hediye çeki sat' }).first().click();
  const sell = page.getByRole('dialog', { name: 'Hediye çeki sat' });
  await sell.getByLabel('Tutar').fill('750');
  await sell.getByText('Kart', { exact: true }).click();
  await sell.getByRole('button', { name: '750 ₺ al ve çeki oluştur' }).click();
  const created = page.getByRole('dialog', { name: 'Hediye çeki hazır' });
  await expect(created.getByText('7K4M-Q2PX')).toBeVisible();
  await created.getByRole('button', { name: 'Kapat' }).last().click();

  const table = page.getByRole('table', { name: 'Hediye çekleri' });
  await table.getByText('R8TD-3HWN').click();
  const drawer = page.getByRole('dialog', { name: /^Hediye çeki/ });
  await drawer.getByRole('button', { name: 'Çeki iptal et' }).click();
  const cancel = page.getByRole('dialog', { name: /iptal/i }).last();
  await cancel.getByLabel('İptal nedeni').fill('Müşteri vazgeçti, tutar nakit iade edildi.');
  await cancel.getByRole('button', { name: 'Çeki iptal et' }).click();
  await expect(page.getByText('Çek iptal edildi')).toBeVisible();
});

test('ödeme alda çek kodu: kalan ve önerilen tutar (KK4)', async ({ page }) => {
  await checkoutDemo(page);
  await giftVoucherRoutes(page);
  await page.goto('/takvim');
  await page.getByRole('button', { name: /^Selin Öztürk/ }).click();
  await page.getByRole('button', { name: 'Tamamla ve ödeme al' }).click();
  const dialog = page.getByRole('dialog', { name: 'Tamamla ve ödeme al' });
  await dialog.getByText('Hediye çeki', { exact: true }).click();
  await dialog.getByLabel('Çek kodu').fill('7k4m-q2px');
  await expect(dialog.getByText(/Kalan 1\.000\s₺/)).toBeVisible();
  await expect(dialog.getByLabel('Tutar')).toHaveValue('1.000');
  await expect(dialog.getByText(/Çekle ödenen tutar bugünkü tahsilata girmez/)).toBeVisible();
});

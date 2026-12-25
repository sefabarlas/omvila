import { expect, test } from '@playwright/test';
import { brandStatusDemo, demoBrandId } from './platform-demo';
import { asAdmin } from './support';

// Dilim 13 KK8, KK11 (T-189): Yönetici markayı askıya alır, ekran askı hâline geçer, sonra yeniden açar.
test('markayı askıya al ve yeniden aç', async ({ page }) => {
  await asAdmin(page);
  const requests = await brandStatusDemo(page, 'Active');
  await page.goto(`/markalar/${demoBrandId}`);
  const card = page.getByRole('region', { name: 'Marka durumu' });
  await expect(card.getByText('Açık', { exact: true })).toBeVisible();

  await card.getByRole('button', { name: 'Askıya al' }).click();
  const suspend = page.getByRole('dialog', { name: 'Markayı askıya al' });
  await expect(suspend.getByText('Yaklaşan 18 randevu')).toBeVisible();
  await suspend.getByRole('button', { name: 'Askıya al' }).click();
  await expect(suspend.getByText('Bildirim durumunu seçin.')).toBeVisible();
  await suspend.getByRole('radio', { name: /Önceden bildirildi/ }).check();
  await suspend.getByLabel('Salona yazılacak not').fill('Görüşmek için bize yazın.');
  await suspend.getByLabel('İç neden').fill('Üç müşteri şikâyeti');
  await suspend.getByRole('button', { name: 'Askıya al' }).click();
  await expect(suspend).toHaveCount(0);
  await expect(page.getByText('Marka askıda.')).toBeVisible();
  await expect(card.getByText('20 Kas 14:10 · Kerem Öz')).toBeVisible();

  await card.getByRole('button', { name: 'Yeniden aç' }).click();
  const reopen = page.getByRole('dialog', { name: 'Markayı yeniden aç' });
  await expect(reopen.getByText('Kuaför Defne · 5 gündür askıda')).toBeVisible();
  await reopen.getByLabel('İç neden').fill('Kaporalar iade edildi');
  await reopen.getByRole('button', { name: 'Yeniden aç' }).click();
  await expect(page.getByText('Marka askıda.')).toHaveCount(0);
  await expect(card.getByText('Açık', { exact: true })).toBeVisible();
  expect(requests).toEqual([
    {
      status: 'Suspended',
      reason: 'Üç müşteri şikâyeti',
      messageToBrand: 'Görüşmek için bize yazın.',
      noticeGiven: true,
    },
    { status: 'Active', reason: 'Kaporalar iade edildi' },
  ]);
});

import { expect, test } from '@playwright/test';
import { brandsDemo, demoBrandId, overviewDemo, usageDemo } from './platform-demo';

// Dilim 12 KK7, KK8, KK10 (T-185): Genel bakış › Tümü → "Dikkat isteyen" süzgeci → marka detayı şeridi → Kullanım sekmesi.
test('dikkat isteyen markadan kullanımına', async ({ page }) => {
  await overviewDemo(page);
  await brandsDemo(page);
  await page.goto('/');
  await page
    .getByRole('region', { name: 'Dikkat isteyen markalar' })
    .getByRole('link', { name: 'Tümü' })
    .click();
  await expect(page).toHaveURL(/\/markalar\?filtre=NeedsAttention$/);
  await expect(page.getByRole('radio', { name: 'Dikkat isteyen' })).toBeChecked();
  const table = page.getByRole('table', { name: 'Markalar' });
  await expect(table.getByRole('row')).toHaveCount(5);
  await expect(table.getByText('Spa Moda')).toHaveCount(0);

  await page.getByText('Tümü', { exact: true }).click();
  await expect(table.getByText('Spa Moda')).toBeVisible();

  await usageDemo(page);
  await page.goto(`/markalar/${demoBrandId}`);
  await expect(
    page.getByText('Son 7 günde 8 randevu; önceki 4 haftanın ortalaması 20.'),
  ).toBeVisible();
  await page.getByRole('tab', { name: 'Kullanım' }).click();
  await expect(page).toHaveURL(/sekme=kullanim$/);
  await expect(
    page.getByRole('region', { name: 'Haftalık randevu' }).getByRole('listitem'),
  ).toHaveCount(8);
  await expect(page.getByText('Bu görüntüleme denetim kaydına yazıldı.')).toBeVisible();
});

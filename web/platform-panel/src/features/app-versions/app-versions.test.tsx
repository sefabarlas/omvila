import { cleanup, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { sessionFixture } from '@/test/fake-api';
import { renderApp } from '@/test/render-app';

// Kural (T-183): platform-paneli/PSurumler bütün rollerde görünür, düzenleme yalnız Yönetici; en düşük sürüm
// yükselirken etkilenecek cihaz uyarısı ve mağaza onayı olmadan kaydedilmez; sürüm biçimi ve sırası denetlenir.
afterEach(cleanup);

const admin = { session: sessionFixture('PlatformAdmin') };

async function openEditor(name: string) {
  await screen.findByRole('table', { name: 'Sürüm kuralları' });
  await userEvent.click(screen.getByRole('button', { name: `Düzenle: ${name}` }));
  return screen.findByRole('dialog', { name: 'Sürüm kuralını düzenle' });
}

describe('uygulama sürümleri', () => {
  it('dört kural satırı, son değişiklik ve açıklama', async () => {
    renderApp('/surumler', admin);
    const table = await screen.findByRole('table', { name: 'Sürüm kuralları' });
    const rows = within(table).getAllByRole('row').slice(1);
    expect(rows).toHaveLength(4);
    const [, , businessIos = table, businessAndroid = table] = rows;
    expect(within(businessIos).getByText('OMVILA İşletme')).toBeTruthy();
    expect(within(businessIos).getByText('1.1.0')).toBeTruthy();
    expect(within(businessIos).getByText('37')).toBeTruthy();
    expect(within(businessIos).getByText('Ayşe Demir · 19 Ara 10:05')).toBeTruthy();
    expect(within(businessAndroid).getByText('Varsayılan')).toBeTruthy();
    expect(screen.getByText(/son 30 günde görülen ve önerilen sürümden eski/)).toBeTruthy();
    expect(screen.getByRole('link', { name: 'Uygulama sürümleri' })).toBeTruthy();
  });

  it('Destek rolünde Düzenle kilitli', async () => {
    renderApp('/surumler');
    await screen.findByRole('table', { name: 'Sürüm kuralları' });
    const buttons = screen.getAllByRole('button', { name: /^Düzenle: ./ });
    expect(buttons).toHaveLength(4);
    for (const button of buttons) {
      expect((button as HTMLButtonElement).disabled).toBe(true);
    }
    expect(
      document.getElementById(buttons[0]?.getAttribute('aria-describedby') ?? '')?.textContent,
    ).toBe('Yönetici yetkisi ister');
  });

  it('en düşük sürümü yükseltmek uyarı ve mağaza onayı ister (If-Match)', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/surumler', { ...admin, calls });
    const dialog = await openEditor('OMVILA İşletme iOS');
    expect(within(dialog).getByText('OMVILA İşletme · iOS')).toBeTruthy();
    const minimum = within(dialog).getByLabelText('En düşük sürüm');
    await userEvent.clear(minimum);
    await userEvent.type(minimum, '1.1.0');
    expect(await within(dialog).findByText('En düşük sürüm 1.0.0 → 1.1.0.')).toBeTruthy();
    expect(
      await within(dialog).findByText(
        'Son 30 günde görülen 37 cihaz güncellemeden uygulamayı kullanamayacak.',
      ),
    ).toBeTruthy();
    const save = within(dialog).getByRole('button', { name: 'Kaydet' });
    expect((save as HTMLButtonElement).disabled).toBe(true);
    await userEvent.click(
      within(dialog).getByRole('checkbox', { name: /^1\.1\.0 App Store'da herkese açık/ }),
    );
    await userEvent.click(save);
    expect(await screen.findByText('Sürüm kuralı kaydedildi')).toBeTruthy();
    const path = '/api/v1/admin/app-version-policies/Business/iOS';
    expect(calls[`PUT ${path} If-Match`]?.[0]).toBe('W/"13"');
    expect(calls[path]?.at(-1)).toEqual({
      minimumVersion: '1.1.0',
      recommendedVersion: '1.1.0',
      storeAvailabilityConfirmed: true,
    });
  });

  it('önerileni değiştirmek onay istemez; biçim ve sıra denetlenir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/surumler', { ...admin, calls });
    const dialog = await openEditor('OMVILA Android');
    const recommended = within(dialog).getByLabelText('Önerilen sürüm');
    await userEvent.clear(recommended);
    await userEvent.type(recommended, '1.1');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Kaydet' }));
    expect(
      await within(dialog).findByText('Sürümü 1.1.0 gibi noktayla ayrılmış üç sayıyla yazın.'),
    ).toBeTruthy();
    await userEvent.clear(recommended);
    await userEvent.type(recommended, '0.9.0');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Kaydet' }));
    expect(
      await within(dialog).findByText('Önerilen sürüm en düşük sürümden eski olamaz.'),
    ).toBeTruthy();
    await userEvent.clear(recommended);
    await userEvent.type(recommended, '1.2.0');
    expect(within(dialog).queryByRole('checkbox')).toBeNull();
    await userEvent.click(within(dialog).getByRole('button', { name: 'Kaydet' }));
    expect(await screen.findByText('Sürüm kuralı kaydedildi')).toBeTruthy();
    expect(calls['/api/v1/admin/app-version-policies/Customer/Android']?.at(-1)).toEqual({
      minimumVersion: '1.0.0',
      recommendedVersion: '1.2.0',
      storeAvailabilityConfirmed: false,
    });
  });

  it('kayıt çakışmasında yenileme önerir', async () => {
    renderApp('/surumler', { ...admin, appVersions: { conflict: true } });
    const dialog = await openEditor('OMVILA iOS');
    const recommended = within(dialog).getByLabelText('Önerilen sürüm');
    await userEvent.clear(recommended);
    await userEvent.type(recommended, '1.0.1');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Kaydet' }));
    expect(await within(dialog).findByText('Kayıt çakışması.')).toBeTruthy();
    expect(within(dialog).getByRole('button', { name: 'Yenile' })).toBeTruthy();
  });
});

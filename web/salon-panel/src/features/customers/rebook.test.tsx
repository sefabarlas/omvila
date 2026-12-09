import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { sessionFixture, staffPermissions } from '../../test/fake-api';
import type { FakeApiOptions } from '../../test/fake-api';
import { customerIds } from '../../test/fake-customers';
import { renderApp } from '../../test/render-app';

// Kural: dilim-07 kabul kriteri 9 (Müşteriler › "Tekrar zamanı" çipi yalnız customer.phone.view ile; liste gecikmeye göre
// sıralı; "Arandı" müşteriyi listeden düşürür; boş hâl MusterilerTekrarBos). Saat: Çarşamba 25 Kasım 2026, 12:00 İstanbul.
afterEach(() => {
  cleanup();
});

function open(path = '/musteriler?filtre=tekrar-zamani', options: FakeApiOptions = {}) {
  const calls: Record<string, unknown[]> = {};
  const result = renderApp(path, { calls, ...options });
  return { ...result, calls };
}

const table = () => screen.findByRole('table', { name: 'Tekrar zamanı gelen müşteriler' });
const rowOf = async (name: string) => {
  const row = (await within(await table()).findByText(name)).closest('tr');
  if (!row) {
    throw new Error(`${name} satırı yok`);
  }

  return row;
};

describe('tekrar zamanı', () => {
  it('çip "Gelmeme riski"nden sonra; tıklayınca liste açılır, adres filtreyi taşır', async () => {
    const { router } = open('/musteriler');
    const chips = await screen.findByRole('group', { name: 'Müşteri filtresi' });
    const labels = within(chips)
      .getAllByRole('radio')
      .map((input) => input.closest('label')?.textContent ?? '');
    const risk = labels.findIndex((label) => label.includes('Gelmeme riski'));
    expect(labels[risk + 1]).toContain('Tekrar zamanı');
    await userEvent.click(within(chips).getByLabelText('Tekrar zamanı'));
    expect(await table()).toBeTruthy();
    expect(router.state.location.search).toEqual({ filtre: 'tekrar-zamani' });
    expect(screen.queryByRole('table', { name: 'Müşteriler' })).toBeNull();
  });

  it('satırlar: son ziyaret ve detay, olağan aralık, gecikme, ziyaret; sıra sunucudan', async () => {
    open();
    expect(
      await screen.findByText('Olağan aralığını geçen, yaklaşan randevusu olmayan müşteriler'),
    ).toBeTruthy();
    const tulin = await rowOf('Tülin Aksoy');
    expect(within(tulin).getByText('0532 901 44 18')).toBeTruthy();
    expect(within(tulin).getByText('14 Eylül')).toBeTruthy();
    expect(within(tulin).getByText('Saç kesimi, Fön · Mert')).toBeTruthy();
    expect(within(tulin).getByText('4 haftada bir')).toBeTruthy();
    expect(within(tulin).getByText('6 hafta gecikti')).toBeTruthy();
    const derya = await rowOf('Derya Şahin');
    expect(within(derya).getByText('Dip boya · Can')).toBeTruthy();
    expect(within(derya).getByText('3 haftada bir')).toBeTruthy();
    expect(within(derya).getByText('2 hafta gecikti')).toBeTruthy();
    const names = within(await table())
      .getAllByRole('row')
      .slice(1)
      .map((row) => row.textContent);
    expect(names[0]).toContain('Tülin Aksoy');
    expect(screen.getByText('2 müşteri · gecikmeye göre sıralı')).toBeTruthy();
  });

  it('Arandı: istek gider, bildirim çıkar, satır düşer, kart açılmaz', async () => {
    const { calls, router } = open();
    await rowOf('Tülin Aksoy');
    await userEvent.click(screen.getByRole('button', { name: 'Arandı, Tülin Aksoy' }));
    expect(await screen.findByText('Tülin Aksoy arandı olarak işaretlendi.')).toBeTruthy();
    await waitFor(() => {
      expect(within(screen.getByRole('table')).queryByText('Tülin Aksoy')).toBeNull();
    });
    expect(calls[`/api/v1/manage/customers/${customerIds.tulin}/rebook-call`]).toHaveLength(1);
    expect(router.state.location.pathname).toBe('/musteriler');
    expect(screen.getByText('1 müşteri · gecikmeye göre sıralı')).toBeTruthy();
  });

  it('satıra tıklayınca müşteri kartı açılır', async () => {
    const { router } = open();
    await userEvent.click(await rowOf('Derya Şahin'));
    await waitFor(() => {
      expect(router.state.location.pathname).toBe(`/musteriler/${customerIds.derya}`);
    });
  });

  it('boş: MusterilerTekrarBos, Tüm müşterileri gör', async () => {
    const { router } = open(undefined, { customers: { rebookEmpty: true } });
    expect(
      await screen.findByRole('heading', { level: 2, name: 'Tekrar zamanı gelen müşteri yok' }),
    ).toBeTruthy();
    await userEvent.click(screen.getByRole('button', { name: 'Tüm müşterileri gör' }));
    expect(await screen.findByRole('table', { name: 'Müşteriler' })).toBeTruthy();
    expect(router.state.location.search).toEqual({});
  });

  it('customer.phone.view yoksa çip yok, adresle de normal liste', async () => {
    const staff = sessionFixture({
      membership: { role: 'Staff', branchIds: [], staffId: '0193a8f0-0000-7000-8000-0000000000c2' },
      permissions: staffPermissions,
    });
    open(undefined, { session: staff });
    expect(await screen.findByRole('table', { name: 'Müşteriler' })).toBeTruthy();
    const chips = screen.getByRole('group', { name: 'Müşteri filtresi' });
    expect(within(chips).queryByLabelText('Tekrar zamanı')).toBeNull();
  });

  it('aramaya yazınca normal aramaya döner', async () => {
    open();
    await rowOf('Tülin Aksoy');
    await userEvent.type(screen.getByRole('searchbox', { name: 'Müşteri ara' }), 'Selin');
    expect(await screen.findByRole('table', { name: 'Müşteriler' })).toBeTruthy();
  });
});

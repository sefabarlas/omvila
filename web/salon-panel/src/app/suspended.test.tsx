import { cleanup, fireEvent, screen, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import type { ManageSession } from './api';
import { sessionFixture, staffPermissions } from '../test/fake-api';
import { renderApp } from '../test/render-app';

// Kural: dilim-13 "Hesabınız askıda" ekranı, KK3 (sahip dışa aktarır, personel aktaramaz) ve KK11 (yeniden açılınca
// panel yeni giriş istemeden çalışır); salon-paneli/HesapAskida, HesapAskidaPersonel.
afterEach(cleanup);

const note = 'Kaporası alınan randevuların verilmediğine dair şikâyetler aldık.';
const suspended = (overrides: Partial<ManageSession> = {}) =>
  sessionFixture({
    suspension: { suspendedUtc: '2026-11-20T11:10:00Z', messageToBrand: note },
    ...overrides,
  });

describe('hesap askıda', () => {
  it('sahip: not, tarih, OMVILA adresi; panel menüsü yok', async () => {
    renderApp('/hizmetler', { session: suspended() });
    expect(await screen.findByRole('heading', { level: 1, name: 'Hesabınız askıda' })).toBeTruthy();
    expect(screen.getByText(/20 Kasım 2026’dan beri kapalı/)).toBeTruthy();
    expect(screen.getByText(note)).toBeTruthy();
    expect(screen.getByRole('link', { name: 'OMVILA’ya yaz' }).getAttribute('href')).toBe(
      'mailto:info@omvila.com.tr',
    );
    expect(screen.queryByRole('navigation', { name: 'Ana menü' })).toBeNull();
  });

  it('sahip verilerini dışa aktarır', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/', { session: suspended(), calls });
    await userEvent.click(await screen.findByRole('button', { name: 'Verileri dışa aktar' }));
    const dialog = await screen.findByRole('dialog', { name: 'Tüm verileri dışa aktar' });
    await userEvent.type(within(dialog).getByRole('textbox'), 'defne@ornek.com');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Dışa aktarma iste' }));
    expect(await screen.findByText('Dışa aktarma isteğiniz alındı')).toBeTruthy();
    expect(calls['/api/v1/manage/brand/data-exports']).toEqual([{ email: 'defne@ornek.com' }]);
  });

  it('personel: not, tarih ve dışa aktarma yok; Yeniden dene marka açılınca paneli getirir', async () => {
    const session = suspended({
      permissions: staffPermissions,
      membership: { role: 'Staff', branchIds: [], staffId: null },
      suspension: { suspendedUtc: '2026-11-20T11:10:00Z' },
    });
    renderApp('/', { session });
    expect(await screen.findByRole('heading', { name: 'İşletme hesabı askıda' })).toBeTruthy();
    expect(screen.getByText(/işletme sahibine danışın/)).toBeTruthy();
    expect(screen.queryByText(/2026/)).toBeNull();
    expect(screen.queryByText('OMVILA’nın notu')).toBeNull();
    expect(screen.queryByRole('button', { name: 'Verileri dışa aktar' })).toBeNull();

    delete session.suspension;
    await userEvent.click(screen.getByRole('button', { name: 'Yeniden dene' }));
    expect(await screen.findByRole('navigation', { name: 'Ana menü' })).toBeTruthy();
  });

  it('panel açıkken askıya alınır: ilk 403 yanıtında ekran değişir; açılınca pencereye dönmek yeter', async () => {
    const session = sessionFixture();
    const failing = { suspended: false };
    renderApp('/', { session, failing });
    const nav = await screen.findByRole('navigation', { name: 'Ana menü' });

    failing.suspended = true;
    session.suspension = { suspendedUtc: '2026-11-25T09:00:00Z', messageToBrand: note };
    await userEvent.click(within(nav).getByRole('link', { name: 'Hizmetler' }));
    expect(await screen.findByRole('heading', { name: 'Hesabınız askıda' })).toBeTruthy();

    failing.suspended = false;
    delete session.suspension;
    fireEvent(window, new Event('visibilitychange'));
    expect(await screen.findByRole('heading', { level: 1, name: 'Hizmetler' })).toBeTruthy();
  });

  it('oturum kapatılabilir', async () => {
    renderApp('/', { session: suspended() });
    await userEvent.click(await screen.findByRole('button', { name: 'Oturumu kapat' }));
    expect(await screen.findByRole('heading', { name: 'Panele giriş' })).toBeTruthy();
  });
});

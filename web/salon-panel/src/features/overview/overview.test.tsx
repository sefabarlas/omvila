import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { sessionFixture } from '../../test/fake-api';
import { renderApp } from '../../test/render-app';

// jsdom'da canvas yok: kart çizimi qr-card.test.ts'te; burada üretim ve indirme izlenir.
const qr = vi.hoisted(() => ({
  render: vi.fn<(url: string, brandName: string) => Promise<Blob>>(() =>
    Promise.resolve(new Blob(['png'])),
  ),
  download: vi.fn(),
}));
vi.mock('@/shared/qr-card', () => ({
  renderQrCard: qr.render,
  qrCardFileName: () => 'kuafor-defne-qr-kart.png',
}));
const story = vi.hoisted(() => ({
  render: vi.fn<(url: string, brandName: string, branchName?: string) => Promise<Blob>>(() =>
    Promise.resolve(new Blob(['png'])),
  ),
}));
vi.mock('@/shared/story-image', () => ({
  renderStoryImage: story.render,
  storyFileName: () => 'kuafor-defne-hikaye.png',
}));
vi.mock('@/shared/download', () => ({ downloadFile: qr.download }));

// Kural: dilim-01 kabul kriteri 1 (kurulumda 1/5), § Alan kuralları (adımlar), salon-paneli/KayitKurulum ve GenelBakisBos
// (selamlama, bloklar 0/—, bağlantı paylaşma), urun-kurallari.md (sahte sayı yok).
afterEach(() => {
  cleanup();
  localStorage.clear();
  qr.render.mockClear();
  qr.download.mockClear();
  story.render.mockClear();
});

describe('kurulum', () => {
  it('1/5 tamamlandı; yapılan adım üstü çizili, diğerleri ekranlarına bağlı', async () => {
    renderApp('/');
    expect(await screen.findByText('1 / 5 tamamlandı')).toBeTruthy();
    expect(screen.getByRole('heading', { name: 'İlk randevunuza 4 adım' })).toBeTruthy();
    const steps = within(
      screen.getByRole('region', { name: 'İlk randevunuza 4 adım' }),
    ).getAllByRole('listitem');
    expect(steps).toHaveLength(5);
    const [done, hours] = steps;
    if (!done || !hours) {
      throw new Error('adımlar eksik');
    }
    expect(within(done).queryByRole('link')).toBeNull();
    expect(
      within(hours)
        .getByRole('link', { name: /Çalışma saatlerinizi girin/ })
        .getAttribute('href'),
    ).toBe('/ayarlar/sube');
    expect(await screen.findByText('omvila.com/kuafor-defne')).toBeTruthy();
    expect(screen.getByText('Merkez şubesi · 2 dk')).toBeTruthy();
  });

  it('"Sonra yaparım" ilk hafta görünümüne geçer ve tarayıcıda hatırlanır', async () => {
    renderApp('/');
    await userEvent.click(await screen.findByRole('button', { name: 'Sonra yaparım' }));
    expect(
      await screen.findByRole('heading', { level: 1, name: 'İyi günler, Defne' }),
    ).toBeTruthy();
    cleanup();
    renderApp('/');
    expect(
      await screen.findByRole('heading', { level: 1, name: 'İyi günler, Defne' }),
    ).toBeTruthy();
  });
});

describe('ilk hafta', () => {
  it('selamlama, tarih ve şube; bloklar 0 ve —; bağlantı kopyalanınca olay bildirilir', async () => {
    const calls: Record<string, unknown[]> = {};
    const writeText = vi.fn(() => Promise.resolve());
    Object.defineProperty(navigator, 'clipboard', { value: { writeText }, configurable: true });
    renderApp('/', {
      session: sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } }),
      doneSteps: ['BusinessCreated', 'WorkingHours', 'Services', 'Staff', 'ShareBookingLink'],
      // Bugün randevu ve onay bekleyen talep yok: GenelBakisBos (dolu hâl approvals/approval.test.tsx).
      calendar: { empty: true },
      calls,
    });

    expect(
      await screen.findByRole('heading', { level: 1, name: 'İyi günler, Defne' }),
    ).toBeTruthy();
    expect(screen.getByText('Çarşamba, 25 Kasım · Merkez')).toBeTruthy();
    // Takvim ve kuyruk yüklenince boş gün: bağlantı kartı ve ilk hafta blokları.
    expect(await screen.findByText('Kurulum tamam')).toBeTruthy();
    const summary = screen.getByRole('group', { name: 'Özet' });
    expect(within(summary).getByText('talep yok')).toBeTruthy();
    expect(within(summary).getByText('—')).toBeTruthy();

    await userEvent.click(screen.getByRole('button', { name: 'Kopyala' }));
    expect(writeText).toHaveBeenCalledWith('https://omvila.com/kuafor-defne');
    expect(await screen.findByText('Bağlantı kopyalandı')).toBeTruthy();
    expect(calls['/api/v1/manage/onboarding/events']?.[0]).toEqual({ event: 'BookingLinkCopied' });
  });

  it('ayar izni olmayan şube müdürü kopyalayınca olay bildirmez', async () => {
    const calls: Record<string, unknown[]> = {};
    Object.defineProperty(navigator, 'clipboard', {
      value: { writeText: () => Promise.resolve() },
      configurable: true,
    });
    renderApp('/', {
      session: sessionFixture({
        permissions: ['report.view', 'calendar.view', 'customer.view'],
        membership: { role: 'BranchManager', branchIds: [], staffId: null },
        brand: { ...sessionFixture().brand, status: 'Active' },
      }),
      calendar: { empty: true },
      calls,
    });
    await userEvent.click(await screen.findByRole('button', { name: 'Kopyala' }));
    await screen.findByText('Bağlantı kopyalandı');
    expect(calls['/api/v1/manage/onboarding/events']).toBeUndefined();
  });

  // Kural: T-40 (2), bildirim-dagitim/QrKart; QR sunucunun verdiği tam adresi taşır, olay QrDownloaded.
  it('"QR kartı indir" kartı PNG olarak indirir ve olayı bildirir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/', {
      session: sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } }),
      calendar: { empty: true },
      calls,
    });
    await userEvent.click(await screen.findByRole('button', { name: 'QR kartı indir' }));
    await waitFor(() => {
      expect(qr.download).toHaveBeenCalledWith(expect.any(Blob), 'kuafor-defne-qr-kart.png');
    });
    expect(qr.render).toHaveBeenCalledWith(
      'https://omvila.com/kuafor-defne',
      sessionFixture().brand.name,
    );
    await waitFor(() => {
      expect(calls['/api/v1/manage/onboarding/events']?.[0]).toEqual({ event: 'QrDownloaded' });
    });
  });

  // Kural: T-40 (2), bildirim-dagitim/Hikaye ve GenelBakisBos (ikinci buton); olay StoryImageDownloaded. Bağlantı
  // marka düzeyinde: şube adı yalnız tek şubeli markada görselde yazar.
  it('"Hikâye görseli indir" görseli PNG olarak indirir ve olayı bildirir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/', {
      session: sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } }),
      calendar: { empty: true },
      calls,
    });
    await userEvent.click(await screen.findByRole('button', { name: 'Hikâye görseli indir' }));
    await waitFor(() => {
      expect(qr.download).toHaveBeenCalledWith(expect.any(Blob), 'kuafor-defne-hikaye.png');
    });
    expect(story.render).toHaveBeenCalledWith(
      'https://omvila.com/kuafor-defne',
      sessionFixture().brand.name,
      'Merkez',
    );
    await waitFor(() => {
      expect(calls['/api/v1/manage/onboarding/events']?.[0]).toEqual({
        event: 'StoryImageDownloaded',
      });
    });
  });

  it('çok şubeli markada hikâye görselinde şube adı yazmaz', async () => {
    const base = sessionFixture();
    renderApp('/', {
      session: sessionFixture({
        brand: { ...base.brand, status: 'Active' },
        branches: [
          { id: '0193a8f0-0000-7000-8000-0000000000b1', name: 'Merkez' },
          { id: '0193a8f0-0000-7000-8000-0000000000b2', name: 'Moda' },
        ],
      }),
      calendar: { empty: true },
    });
    await userEvent.click(await screen.findByRole('button', { name: 'Hikâye görseli indir' }));
    await waitFor(() => {
      expect(story.render).toHaveBeenCalledWith(
        'https://omvila.com/kuafor-defne',
        base.brand.name,
        undefined,
      );
    });
  });

  it('QR kartı üretilemezse hata bildirimi çıkar, olay bildirilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    qr.render.mockRejectedValueOnce(new Error('canvas'));
    renderApp('/', {
      session: sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } }),
      calendar: { empty: true },
      calls,
    });
    await userEvent.click(await screen.findByRole('button', { name: 'QR kartı indir' }));
    expect(await screen.findByText('QR kartı hazırlanamadı')).toBeTruthy();
    expect(calls['/api/v1/manage/onboarding/events']).toBeUndefined();
  });
});

// Kural: dilim-06 KK6, salon-paneli/GenelBakis ("BU HAFTA DOLULUK %74 · geçen hafta %68", "Bu hafta doluluk · personel
// bazında"); manageGetOverview (T-120). "Hedefin %72'si" sözleşmede yok (T-116).
describe('bu hafta doluluk', () => {
  const active = sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } });

  it('bento ciro ve doluluk; personel satırları doluluğa göre', async () => {
    renderApp('/', { session: active });
    const summary = await screen.findByRole('group', { name: 'Özet' });
    expect(await within(summary).findByText('%74')).toBeTruthy();
    expect(within(summary).getByText('geçen hafta %68')).toBeTruthy();
    expect(within(summary).getByText('3.340 ₺')).toBeTruthy();
    expect(within(summary).queryByText(/hedefin/)).toBeNull();

    const card = screen.getByRole('region', { name: 'Bu hafta doluluk' });
    const meters = within(card).getAllByRole('meter');
    expect(meters.map((m) => m.getAttribute('aria-label'))).toEqual([
      'Defne Kaya doluluk',
      'Mert Demir doluluk',
      'Can Yücel doluluk',
      'Zeynep Aksoy doluluk',
    ]);
    expect(meters[0]?.getAttribute('aria-valuenow')).toBe('86');
    expect(within(card).getByText('%61')).toBeTruthy();
  });

  it('çalışma dakikası yoksa "—" ve açıklama', async () => {
    renderApp('/', { session: active, reports: { noWorkingMinutes: true } });
    const card = await screen.findByRole('region', { name: 'Bu hafta doluluk' });
    expect(
      await within(card).findByText('Bu hafta çalışma saati tanımlı personel yok.'),
    ).toBeTruthy();
    const summary = screen.getByRole('group', { name: 'Özet' });
    expect(within(summary).getByText('çalışma saati yok')).toBeTruthy();
  });
});

// Kural: salon-paneli/GenelBakis "Dikkat isteyenler" ("Ece Koç gelmedi olarak işaretlendi · 12:30 randevusu · 15 dk içinde
// check-in yapılmadı · Geldiyse geri al"); manageGetOverview noShows + noShowAfterMinutes, manageUndoNoShow (If-Match satırdaki
// version); appointment.checkin yoksa "İncele".
describe('gelmedi satırı', () => {
  const active = sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } });

  it('satır metni ve "Geldiyse geri al" satırdaki sürümle geri alır', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/', { session: active, calls, reports: { noShows: true } });
    const attention = await screen.findByRole('region', { name: 'Dikkat isteyenler' });
    expect(await within(attention).findByText('Ece Koç gelmedi olarak işaretlendi')).toBeTruthy();
    expect(
      within(attention).getByText('10:30 randevusu · 15 dk içinde check-in yapılmadı'),
    ).toBeTruthy();

    await userEvent.click(
      within(attention).getByRole('button', { name: 'Geldiyse geri al: Ece Koç' }),
    );
    expect(await screen.findByText('Ece Koç geldi olarak işaretlendi')).toBeTruthy();
    expect(
      calls[
        'POST /api/v1/manage/appointments/0193a8f0-0000-7000-8000-00000000a004/undo-no-show If-Match'
      ],
    ).toEqual(['1']);
  });

  it('check-in izni yoksa "İncele"', async () => {
    const session = sessionFixture({
      ...active,
      permissions: active.permissions.filter((p) => p !== 'appointment.checkin'),
    });
    renderApp('/', { session, reports: { noShows: true } });
    const attention = await screen.findByRole('region', { name: 'Dikkat isteyenler' });
    expect(await within(attention).findByRole('button', { name: 'İncele: Ece Koç' })).toBeTruthy();
    expect(within(attention).queryByRole('button', { name: /Geldiyse geri al/ })).toBeNull();
  });
});

// Kural: dilim-07 kabul kriteri 10 (Dikkat isteyenler'de "N müşterinin tekrar zamanı geldi" ve ilk iki ad; "Listeyi aç"
// çipi seçili Müşteriler'i açar; liste boşken veya customer.phone.view yoksa satır yok).
describe('tekrar zamanı satırı', () => {
  const active = sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } });

  it('sayı ve adlar; Listeyi aç Müşteriler › Tekrar zamanı', async () => {
    const { router } = renderApp('/', { session: active, reports: { noShows: true } });
    const attention = await screen.findByRole('region', { name: 'Dikkat isteyenler' });
    expect(await within(attention).findByText('2 müşterinin tekrar zamanı geldi')).toBeTruthy();
    expect(
      within(attention).getByText('Tülin Aksoy, Derya Şahin · olağan aralıklarını geçtiler'),
    ).toBeTruthy();
    await userEvent.click(within(attention).getByRole('button', { name: 'Listeyi aç' }));
    await waitFor(() => {
      expect(router.state.location.pathname).toBe('/musteriler');
    });
    expect(router.state.location.search).toEqual({ filtre: 'tekrar-zamani' });
    expect(
      await screen.findByRole('table', { name: 'Tekrar zamanı gelen müşteriler' }),
    ).toBeTruthy();
  });

  it('liste boşken satır yok', async () => {
    renderApp('/', {
      session: active,
      reports: { noShows: true },
      customers: { rebookEmpty: true },
    });
    const attention = await screen.findByRole('region', { name: 'Dikkat isteyenler' });
    expect(await within(attention).findByText('Ece Koç gelmedi olarak işaretlendi')).toBeTruthy();
    expect(within(attention).queryByText(/tekrar zamanı geldi/)).toBeNull();
  });

  it('customer.phone.view yoksa satır yok', async () => {
    const session = sessionFixture({
      ...active,
      permissions: active.permissions.filter((p) => p !== 'customer.phone.view'),
    });
    renderApp('/', { session, reports: { noShows: true } });
    const attention = await screen.findByRole('region', { name: 'Dikkat isteyenler' });
    expect(await within(attention).findByText('Ece Koç gelmedi olarak işaretlendi')).toBeTruthy();
    expect(within(attention).queryByText(/tekrar zamanı geldi/)).toBeNull();
  });
});

// Kural: salon-panel/AGENTS.md § Düzen (üst barda tek primary eylem), salon-paneli/GenelBakis ve GenelBakisBos
// ("Randevu ekle"), dilim-02 kabul kriteri 17 (salt okunurda pasif ve nedeni yazar).
describe('üst bar "Randevu ekle"', () => {
  const active = sessionFixture({ brand: { ...sessionFixture().brand, status: 'Active' } });

  it('yeni randevu penceresini açar', async () => {
    renderApp('/', { session: active });
    await userEvent.click(await screen.findByRole('button', { name: 'Randevu ekle' }));
    expect(await screen.findByRole('dialog', { name: 'Yeni randevu' })).toBeTruthy();
  });

  it('salt okunur abonelikte pasif ve nedeni yazar', async () => {
    renderApp('/', {
      session: sessionFixture({
        brand: { ...sessionFixture().brand, status: 'Active' },
        subscription: { status: 'ReadOnly', trialEndsOn: null },
      }),
    });
    const button = await screen.findByRole('button', { name: 'Randevu ekle' });
    expect(button.hasAttribute('disabled')).toBe(true);
    expect(screen.getByText('Abonelik salt okunur; yeni randevu eklenemez.')).toBeTruthy();
  });

  it('appointment.create izni yoksa görünmez', async () => {
    renderApp('/', {
      session: sessionFixture({
        permissions: ['report.view', 'calendar.view', 'customer.view'],
        membership: { role: 'BranchManager', branchIds: [], staffId: null },
        brand: { ...sessionFixture().brand, status: 'Active' },
      }),
      calendar: { empty: true },
    });
    await screen.findByRole('heading', { level: 1 });
    expect(screen.queryByRole('button', { name: 'Randevu ekle' })).toBeNull();
  });
});

import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import { sessionFixture } from '../../test/fake-api';
import type { FakeApiOptions } from '../../test/fake-api';
import { customerIds } from '../../test/fake-customers';
import { renderApp } from '../../test/render-app';

// Kural: acik-sorular.md T-176 (8) (a), (b), (f), (g); T-177: canlıya WhatsApp açık, SMS kapalı çıkılır. Metinler açık
// kanala göre yazılır, yalnız SMS'le giden işler (elle SMS, davet SMS'i, sıra yaklaştı) vaat edilmez.
afterEach(() => {
  cleanup();
  localStorage.clear();
});

const session = (whatsAppEnabled: boolean, smsEnabled: boolean) =>
  sessionFixture({
    brand: { ...sessionFixture().brand, status: 'Active' },
    messageChannels: { whatsAppEnabled, smsEnabled },
  });
const launch = session(true, false);
const both = session(true, true);

async function openDeposit(options: FakeApiOptions) {
  renderApp('/takvim', { session: launch, ...options });
  await userEvent.click(await screen.findByRole('button', { name: /^Gizem Arslan, Fön/ }));
  const drawer = await screen.findByRole('dialog');
  await within(drawer).findByRole('region', { name: 'Randevu durumu' });
  return drawer;
}

describe('Bildirimler ve SMS: kanal durumu', () => {
  it('SMS kapalı: WhatsApp kartı "Açık", anahtar yok; sıra yaklaştı gönderilmiyor; davet bildirimle; SMS şablonları sonra kullanılır', async () => {
    renderApp('/ayarlar/bildirimler', { session: launch });
    expect(await screen.findByRole('heading', { name: 'WhatsApp' })).toBeTruthy();
    expect(screen.getByText('Açık')).toBeTruthy();
    expect(screen.getByText(/SMS açılana kadar kapatılamaz\.$/)).toBeTruthy();
    expect(screen.queryByRole('switch', { name: /WhatsApp/ })).toBeNull();
    expect(screen.getByText('Sıra yaklaştı')).toBeTruthy();
    expect(screen.getByText('Gönderilmiyor')).toBeTruthy();
    // Kural: T-177 (b), ürün sahibi kararı 14.12.2026: davet yalnız push ile gider, anahtar durur.
    expect(screen.getByRole('switch', { name: 'Değerlendirme daveti' })).toBeTruthy();
    expect(
      screen.getByText(
        'Randevu tamamlandığında OMVILA uygulaması olan müşteriye bildirim olarak gider.',
      ),
    ).toBeTruthy();
    expect(screen.getByText(/önce bildirim gider, ulaşmazsa WhatsApp\.$/)).toBeTruthy();
    expect(
      screen.getByText(
        'SMS açılınca kullanılır. WhatsApp mesajları Meta onaylı sabit metinle gider, düzenlenmez.',
      ),
    ).toBeTruthy();
    expect(screen.getByText('Kontör biterse WhatsApp mesajı gönderilmez.')).toBeTruthy();
    const sent = screen.getByRole('region', { name: 'Bu ay gönderilen' });
    expect(within(sent).getByText('120')).toBeTruthy();
    expect(within(sent).getByText('WhatsApp mesajı · 1.904 bildirim')).toBeTruthy();
    const sender = screen.getByRole('region', { name: 'Gönderen adı' });
    expect(within(sender).getByText('SMS açılınca kullanılır')).toBeTruthy();
  });

  it('SMS kapalıyken davet kapatılıp kaydedilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/bildirimler', { session: launch, calls });
    await userEvent.click(await screen.findByRole('switch', { name: 'Değerlendirme daveti' }));
    await userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));
    await waitFor(() => {
      expect(calls['/api/v1/manage/brand/notification-settings']?.[0]).toMatchObject({
        reviewInviteEnabled: false,
      });
    });
  });

  it('SMS de açık: ulaşmayan mesaj SMS ile gider, davet yine yalnız bildirimle gider', async () => {
    renderApp('/ayarlar/bildirimler', { session: both });
    expect(
      await screen.findByText(
        /WhatsApp'a ulaşmayan mesaj ve SMS'i seçen müşterinin mesajları SMS ile gider\./,
      ),
    ).toBeTruthy();
    expect(
      screen.getByText(
        'Randevu tamamlandığında OMVILA uygulaması olan müşteriye bildirim olarak gider.',
      ),
    ).toBeTruthy();
    expect(screen.getByText('SMS · 120 WhatsApp · 1.904 bildirim')).toBeTruthy();
    expect(screen.getByText('Kontör biterse WhatsApp mesajı ve SMS gönderilmez.')).toBeTruthy();
  });

  // Kural: KARAR-GUNLUGU K3 — salon anahtarı yalnız SMS açıkken kullanılır; kapalıysa bütün müşteri mesajları SMS.
  it('SMS de açık: "Müşteri mesajlarını WhatsApp ile gönder" anahtarı kapatılıp kaydedilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/bildirimler', { session: both, calls });
    const toggle = await screen.findByRole('switch', {
      name: 'Müşteri mesajlarını WhatsApp ile gönder',
    });
    expect(toggle).toHaveProperty('checked', true);
    expect(
      screen.getByText(
        /WhatsApp'a ulaşmayan mesaj ve SMS'i seçen müşterinin mesajları SMS ile gider\. Kapatırsanız bütün mesajlar SMS ile gider\.$/,
      ),
    ).toBeTruthy();
    expect(screen.queryByText('Açık')).toBeNull();
    await userEvent.click(toggle);
    await userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));
    await waitFor(() => {
      expect(calls['/api/v1/manage/brand/notification-settings']?.[0]).toMatchObject({
        whatsAppEnabled: false,
      });
    });
  });

  it('SMS kapalıyken anahtar gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/bildirimler', { session: launch, calls });
    await userEvent.click(await screen.findByRole('switch', { name: 'Değerlendirme daveti' }));
    await userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));
    await waitFor(() => {
      expect(calls['/api/v1/manage/brand/notification-settings']?.[0]).toBeTruthy();
    });
    expect(calls['/api/v1/manage/brand/notification-settings']?.[0]).not.toHaveProperty(
      'whatsAppEnabled',
    );
  });

  it('salon anahtarı kapalı (oturum yalnız SMS der): kart kalır, anahtar yeniden açılabilir', async () => {
    renderApp('/ayarlar/bildirimler', {
      session: session(false, true),
      notificationSettings: { whatsAppEnabled: false },
    });
    const toggle = await screen.findByRole('switch', {
      name: 'Müşteri mesajlarını WhatsApp ile gönder',
    });
    expect(toggle).toHaveProperty('checked', false);
  });

  it('WhatsApp kapalı (yalnız SMS): kart yok', async () => {
    renderApp('/ayarlar/bildirimler', { session: session(false, true) });
    await screen.findByRole('heading', { name: 'Hatırlatmalar' });
    expect(screen.queryByRole('heading', { name: 'WhatsApp' })).toBeNull();
    expect(screen.getByText('Kontör biterse SMS gönderilmez.')).toBeTruthy();
  });
});

describe('SMS kapalıyken gizlenenler', () => {
  it('müşteri kartı: "SMS gönder" yok, son bildirimin kanalı var', async () => {
    renderApp(`/musteriler/${customerIds.selin}`, { session: launch });
    expect((await screen.findByText('Son bildirim')).nextElementSibling?.textContent).toBe(
      'WhatsApp · teslim edildi',
    );
    expect(screen.getByRole('button', { name: 'Paket sat' })).toBeTruthy();
    expect(screen.queryByRole('button', { name: 'SMS gönder' })).toBeNull();
  });

  it('personel ekle: davet anahtarı yok, davet istenmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { session: launch, calls, withServices: true });
    await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(screen.getByRole('button', { name: 'Personel ekle' }));
    const drawer = await screen.findByRole('dialog', { name: 'Personel ekle' });
    await userEvent.type(within(drawer).getByRole('textbox', { name: 'Ad soyad' }), 'Deniz Kara');
    await userEvent.type(
      within(drawer).getByRole('textbox', { name: 'Cep telefonu' }),
      '0538 274 19 05',
    );
    expect(within(drawer).queryByRole('switch', { name: /Davet/ })).toBeNull();
    await userEvent.click(within(drawer).getByRole('button', { name: 'Personeli ekle' }));
    expect(await screen.findByText('Deniz Kara eklendi')).toBeTruthy();
    expect(calls['/api/v1/manage/staff']?.[0]).toMatchObject({ sendInvite: false });
  });
});

describe('"Müşteriye ulaşılamadı" (RandevuPanelKapora)', () => {
  it('kapora isteği ulaşmadı: şerit, "Otomatik iptal: Kapalı", eylemler durur', async () => {
    const drawer = await openDeposit({
      calendar: { deposits: true, undeliveredEvent: 'deposit.awaiting' },
    });
    expect(within(drawer).getByText('Müşteriye ulaşılamadı.')).toBeTruthy();
    expect(
      within(drawer).getByText(
        'Kapora isteği teslim edilmedi. Müşteriyi arayın; siz işlem yapana kadar randevu iptal olmaz.',
      ),
    ).toBeTruthy();
    expect(within(drawer).getByText('Otomatik iptal').nextElementSibling?.textContent).toBe(
      'Kapalı',
    );
    expect(within(drawer).queryByText('Kalan süre')).toBeNull();
    for (const name of ['Hatırlat', 'Kaporasız onayla', 'Kapora geldi', 'Reddet']) {
      expect(within(drawer).getByRole('button', { name })).toBeTruthy();
    }
  });

  it('başka mesaj ulaşmadı: mesajın adı yazılır, süre sayılmaya devam eder', async () => {
    const drawer = await openDeposit({
      calendar: { deposits: true, undeliveredEvent: 'appointment.reminder' },
    });
    expect(within(drawer).getByText('Hatırlatma teslim edilmedi. Müşteriyi arayın.')).toBeTruthy();
    expect(within(drawer).getByText('Kalan süre')).toBeTruthy();
  });

  it('mesaj ulaştı: şerit yok', async () => {
    const drawer = await openDeposit({ calendar: { deposits: true } });
    expect(within(drawer).queryByText('Müşteriye ulaşılamadı.')).toBeNull();
  });
});

// Kural: KARAR-GUNLUGU K3, T-176 (8) — MusteriEkle: kanal metni açık kanala göre; WhatsApp açıkken bilgilendirme notu.
describe('Müşteri ekle: kanal notu', () => {
  async function openAdd(options: FakeApiOptions) {
    renderApp('/musteriler', options);
    await userEvent.click(await screen.findByRole('button', { name: 'Müşteri ekle' }));
    return screen.findByRole('dialog', { name: 'Müşteri ekle' });
  }

  it('WhatsApp ve SMS açık: ulaşmazsa SMS; müşteri SMS seçebilir', async () => {
    const dialog = await openAdd({ session: both });
    expect(
      within(dialog).getByText(
        "Onay, hatırlatma ve değişiklik mesajları WhatsApp'tan, ulaşmazsa SMS ile gider.",
      ),
    ).toBeTruthy();
    expect(
      within(dialog).getByText(
        "Mesajları işletmeniz adına OMVILA gönderir. Müşteriyi WhatsApp kullanımı konusunda siz bilgilendirirsiniz; müşteri SMS'i online randevuda veya OMVILA uygulamasında seçebilir.",
      ),
    ).toBeTruthy();
  });

  it('yalnız WhatsApp: SMS seçimi vaat edilmez', async () => {
    const dialog = await openAdd({ session: launch });
    expect(
      within(dialog).getByText("Onay, hatırlatma ve değişiklik mesajları WhatsApp'tan gider."),
    ).toBeTruthy();
    expect(
      within(dialog).getByText(
        'Mesajları işletmeniz adına OMVILA gönderir. Müşteriyi WhatsApp kullanımı konusunda siz bilgilendirirsiniz.',
      ),
    ).toBeTruthy();
  });
});

describe('Müşteri kartı: mesaj tercihi', () => {
  it('tercih kaydı yoksa satır yok', async () => {
    renderApp(`/musteriler/${customerIds.derya}`, { session: both });
    const card = await screen.findByRole('region', { name: 'Müşteri' });
    expect(within(card).queryByText('Mesaj tercihi')).toBeNull();
  });
});

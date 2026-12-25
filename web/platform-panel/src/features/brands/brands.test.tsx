import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it } from 'vitest';
import {
  brandId,
  emptyUsageFixture,
  newBrandPatch,
  sessionFixture,
  sessionsFixture,
  suspendedBrandPatch,
} from '@/test/fake-api';
import { renderApp } from '@/test/render-app';

// Kural: platform-paneli/PMarkalar ve PMarkaDetay (KK4, KK5): süzgeç, arama, imleç; Özet; "Bu görüntüleme denetim
// kaydına yazıldı"; telefon maskeli; Destek rolünde kontör ve plan butonları pasif ("Yönetici yetkisi ister");
// Yönetici kontör ekler ve planı If-Match ile değiştirir (plan_limit_exceeded, 412).
afterEach(cleanup);

const admin = { session: sessionFixture('PlatformAdmin') };

describe('markalar', () => {
  it('tablo, sayılar ve durum rozetleri', async () => {
    renderApp('/markalar');
    const table = await screen.findByRole('table', { name: 'Markalar' });
    expect(screen.getByText('412 aktif · 64 denemede')).toBeTruthy();
    expect(within(table).getByText('Deneme · 9 gün')).toBeTruthy();
    expect(within(table).getByText('Ödeme gecikti')).toBeTruthy();
    // Dilim 12 KK7: "Dikkat" sütunu; işareti olmayan markada çizgi.
    expect(within(table).getByText('Ödeme gecikti · 6 gün')).toBeTruthy();
    expect(within(table).getByText('Giriş yok · 30+ gün')).toBeTruthy();
    expect(within(table).getAllByText('—')).toHaveLength(2);
    expect(within(table).getByText('Salt okunur')).toBeTruthy();
    expect(within(table).getByText('Berber · Ankara')).toBeTruthy();
    expect(screen.queryByRole('button', { name: 'Dışa aktar' })).toBeNull();
  });

  it('süzgeç çipi sözleşmedeki filtreyi gönderir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/markalar', { calls });
    await screen.findByRole('table', { name: 'Markalar' });
    await userEvent.click(screen.getByRole('radio', { name: 'Kapora açık' }));
    const table = await screen.findByRole('table', { name: 'Markalar' });
    expect(await within(table).findByText('Kuaför Defne')).toBeTruthy();
    expect(within(table).queryByText('Berber Kaan')).toBeNull();
    expect(calls['/api/v1/admin/brands']?.at(-1)).toEqual({
      filter: 'DepositEnabled',
      limit: '25',
    });
  });

  // Dilim 12 KK8 (PMarkalarDikkat).
  it('Dikkat isteyen süzgeci yalnız işareti olan markaları gösterir', async () => {
    const calls: Record<string, unknown[]> = {};
    const { router } = renderApp('/markalar', { calls });
    await screen.findByRole('table', { name: 'Markalar' });
    await userEvent.click(screen.getByRole('radio', { name: 'Dikkat isteyen' }));
    expect(router.state.location.search).toEqual({ filtre: 'NeedsAttention' });
    await waitFor(() => {
      expect(screen.queryByText('Kuaför Defne')).toBeNull();
    });
    expect(screen.getByText('Berber Kaan')).toBeTruthy();
    expect(calls['/api/v1/admin/brands']?.at(-1)).toEqual({
      filter: 'NeedsAttention',
      limit: '25',
    });
  });

  it('arama sonucu yoksa boş hâl', async () => {
    renderApp('/markalar?q=yok');
    expect(await screen.findByRole('heading', { name: 'Aramaya uyan marka yok' })).toBeTruthy();
  });

  it('imleçle sayfalama: Daha fazla göster', async () => {
    renderApp('/markalar', { paged: true });
    const table = await screen.findByRole('table', { name: 'Markalar' });
    expect(within(table).queryByText('Saç Atölyesi')).toBeNull();
    await userEvent.click(screen.getByRole('button', { name: 'Daha fazla göster' }));
    expect(await within(table).findByText('Saç Atölyesi')).toBeTruthy();
    expect(screen.queryByRole('button', { name: 'Daha fazla göster' })).toBeNull();
  });
});

describe('marka detayı', () => {
  it('özet kartları, marka bilgileri, kontör hareketleri ve denetim notu (Destek)', async () => {
    renderApp(`/markalar/${brandId}`);
    expect(await screen.findByRole('heading', { level: 1, name: 'Kuaför Defne' })).toBeTruthy();
    expect(screen.getByText('Kuaför · İstanbul · 2 şube · kayıt 11 Kasım')).toBeTruthy();
    const summary = await screen.findByRole('group', { name: 'Marka özeti' });
    expect(within(summary).getByText('Salon planı · 9 gün kaldı')).toBeTruthy();
    expect(within(summary).getByText('SMS · tahmini 26 gün yeter')).toBeTruthy();
    expect(within(summary).getByText('18 Kasım bildirildi · eşleştirme bekliyor')).toBeTruthy();

    const facts = screen.getByRole('region', { name: 'Marka bilgileri' });
    expect(within(facts).getByText('Defne Kaya · 0532 *** ** 05')).toBeTruthy();
    expect(within(facts).getByText('omvila.com/kuafor-defne')).toBeTruthy();
    expect(within(facts).getByText('3 personelde bağlı (tek yönlü)')).toBeTruthy();
    expect(within(facts).getByText('OMVILA (varsayılan) · başvuru yok')).toBeTruthy();

    const credits = screen.getByRole('table', { name: 'Kontör hareketleri' });
    expect(within(credits).getByText('Paket satın alındı · 1.000 SMS')).toBeTruthy();
    expect(within(credits).getByText('+1.000')).toBeTruthy();
    expect(within(credits).getByText('−46')).toBeTruthy();

    expect(screen.getByText('Bu görüntüleme denetim kaydına yazıldı.')).toBeTruthy();
    expect(screen.getByText(/yönetici yetkisi ister/)).toBeTruthy();
  });

  it('Destek rolünde kontör ve plan butonları pasif, nedeni yazar', async () => {
    renderApp(`/markalar/${brandId}`);
    const grant = await screen.findByRole('button', { name: 'Kontör ekle' });
    const plan = screen.getByRole('button', { name: 'Planı değiştir' });
    for (const button of [grant, plan]) {
      expect((button as HTMLButtonElement).disabled).toBe(true);
      const describedBy = button.getAttribute('aria-describedby') ?? '';
      expect(document.getElementById(describedBy)?.textContent).toBe('Yönetici yetkisi ister');
    }
  });

  it('sekmeler: Kontör defteri ve boş fatura listesi', async () => {
    const { router } = renderApp(`/markalar/${brandId}`, admin);
    await userEvent.click(await screen.findByRole('tab', { name: 'Kontör' }));
    expect(router.state.location.search).toEqual({ sekme: 'kontor' });
    const panel = await screen.findByRole('tabpanel');
    expect(await within(panel).findByText('Deneme hediyesi')).toBeTruthy();
    await userEvent.click(screen.getByRole('tab', { name: 'Abonelik ve fatura' }));
    expect(await screen.findByRole('heading', { name: 'Henüz fatura yok' })).toBeTruthy();
  });

  // Dilim 12 KK1, KK3 (PMarkaDetay, PMarkaDetayKurulum).
  it('Zaman çizelgesi ve son giriş; kurulumu bitmiş markada Kurulum kartı yok', async () => {
    renderApp(`/markalar/${brandId}`);
    const timeline = await screen.findByRole('region', { name: 'Zaman çizelgesi' });
    expect(within(timeline).getByText('11 Kas 10:24')).toBeTruthy();
    expect(within(timeline).getByText('12 Kas 09:18')).toBeTruthy();
    expect(within(timeline).getAllByText('Henüz yok')).toHaveLength(1);
    expect(screen.getByText('Bugün 09:12 · Defne Kaya')).toBeTruthy();
    expect(screen.queryByRole('region', { name: 'Kurulum' })).toBeNull();
  });

  it('Kurulum kartı: adımlar, sayaç ve randevu alınamadığı', async () => {
    renderApp(`/markalar/${brandId}`, { brand: newBrandPatch });
    const setup = await screen.findByRole('region', { name: 'Kurulum' });
    expect(within(setup).getByText('1/5 tamam')).toBeTruthy();
    expect(within(setup).getAllByText('Eksik')).toHaveLength(4);
    expect(
      within(setup).getByText(
        'Çalışma saatleri ve hizmet girilene kadar rezervasyon sayfasından randevu alınamaz.',
      ),
    ).toBeTruthy();
    expect(screen.getByText('Henüz randevu yok')).toBeTruthy();
    expect(screen.getByText('16 Kas 22:36 · Defne Kaya')).toBeTruthy();
    expect(screen.getAllByText('Henüz yok')).toHaveLength(4);
  });

  it('randevu alınabiliyorsa Kurulum kartında uyarı yok; hiç girilmediyse son giriş çizgi', async () => {
    const onboarding = newBrandPatch.onboarding;
    renderApp(`/markalar/${brandId}`, {
      brand: {
        onboarding: onboarding ? { ...onboarding, canTakeBookings: true } : null,
        lastSignIn: null,
      },
    });
    await screen.findByRole('region', { name: 'Kurulum' });
    expect(screen.queryByText(/randevu alınamaz/)).toBeNull();
    expect(screen.getByText('Son giriş').nextElementSibling?.textContent).toBe('—');
  });

  // Dilim 12 KK2 (PMarkaDetayEtkinlik, PMarkaDetayEtkinlikBos).
  it('Etkinlik: girişler, cihazlar ve denetim notu', async () => {
    const { router } = renderApp(`/markalar/${brandId}`);
    await userEvent.click(await screen.findByRole('tab', { name: 'Etkinlik' }));
    expect(router.state.location.search).toEqual({ sekme: 'etkinlik' });
    const table = await screen.findByRole('table', { name: 'Girişler' });
    expect(screen.getByText('son 30 gün · 2 giriş')).toBeTruthy();
    const [, owner, manager] = within(table).getAllByRole('row');
    expect(owner?.textContent).toContain('İşletme sahibiWeb20 Kas 09:1220 Kas 09:48Açık');
    expect(manager?.textContent).toContain(
      'Şube yöneticisiİşletme uygulaması19 Kas 08:5519 Kas 19:03Kapandı · 19 Kas 19:05',
    );
    const devices = screen.getByRole('table', { name: 'İşletme uygulaması cihazları' });
    expect(within(devices).getByText('iPhone')).toBeTruthy();
    expect(within(devices).getByText('1.0.0')).toBeTruthy();
    expect(screen.getByText('Bu görüntüleme denetim kaydına yazıldı.')).toBeTruthy();
  });

  it('Etkinlik: sonraki sayfa imleçle eklenir; toplam ancak hepsi yüklenince yazar', async () => {
    const calls: Record<string, unknown[]> = {};
    const [first, second] = sessionsFixture.items;
    renderApp(`/markalar/${brandId}?sekme=etkinlik`, {
      calls,
      sessions: { ...sessionsFixture, items: first ? [first] : [], nextCursor: 'sayfa-2' },
      moreSessions: { ...sessionsFixture, items: second ? [second] : [] },
    });
    await screen.findByRole('table', { name: 'Girişler' });
    expect(screen.queryByText(/giriş$/)).toBeNull();
    await userEvent.click(screen.getByRole('button', { name: 'Daha fazla göster' }));
    expect(await screen.findByText('son 30 gün · 2 giriş')).toBeTruthy();
    expect(calls[`/api/v1/admin/brands/${brandId}/sessions`]?.at(-1)).toEqual({
      limit: '25',
      cursor: 'sayfa-2',
    });
  });

  it('Etkinlik boş hâli son girişi yazar; uygulama cihazı yoksa tablosu görünmez', async () => {
    renderApp(`/markalar/${brandId}?sekme=etkinlik`, {
      brand: { lastSignIn: { signedInUtc: '2026-10-14T09:00:00Z', fullName: 'Kaan Er' } },
      sessions: { items: [], nextCursor: null, devices: [] },
    });
    expect(await screen.findByRole('heading', { name: 'Son 30 günde giriş yok' })).toBeTruthy();
    expect(
      await screen.findByText('Son giriş 14 Ekim, Kaan Er. Daha eski oturum kayıtları silinir.'),
    ).toBeTruthy();
    expect(screen.queryByRole('table')).toBeNull();
  });

  // Dilim 12 KK4–KK7 (PMarkaDetayKullanim, PMarkaDetayKullanimBos).
  it('Kullanım: haftalar, özellikler, iletilemeyen mesajlar ve dikkat şeridi', async () => {
    const { router } = renderApp(`/markalar/${brandId}`, {
      brand: {
        attention: [
          { reason: 'CreditsDepleted' },
          { reason: 'AppointmentDrop', recentAppointmentCount: 8, weeklyAppointmentAverage: 20 },
        ],
      },
    });
    expect((await screen.findByText('Kontör bitti.')).closest('[role=status]')?.textContent).toBe(
      "Kontör bitti. Bakiye 0; randevu SMS'leri gönderilmiyor.Randevu düştü. Son 7 günde 8 randevu; önceki 4 haftanın ortalaması 20.",
    );
    await userEvent.click(screen.getByRole('tab', { name: 'Kullanım' }));
    expect(router.state.location.search).toEqual({ sekme: 'kullanim' });

    const weeks = await screen.findByRole('region', { name: 'Haftalık randevu' });
    const rows = within(weeks).getAllByRole('listitem');
    expect(rows).toHaveLength(8);
    expect(rows[0]?.textContent).toBe('28 Eyl – 4 Eki22 · 10 online');
    expect(rows[1]?.textContent).toBe('5 – 11 Eki24 · 11 online');
    expect(rows[7]?.textContent).toBe('Bu hafta6 · 2 online');

    const features = screen.getByRole('region', { name: 'Kullandığı özellikler' });
    expect(
      within(features)
        .getAllByRole('listitem')
        .map((row) => row.textContent),
    ).toEqual([
      'Kapora havalesi9 kapora geldiKullanıyor',
      'Kasa61 ödeme kaydıKullanıyor',
      'PaketlerSatış yokKullanmıyor',
      'Sadakat kartıKapalıKullanmıyor',
      'Hediye çekiSatış yokKullanmıyor',
      'Ürün satışıSatış yokKullanmıyor',
      'İşletme uygulaması2 cihazKullanıyor',
    ]);

    const messages = screen.getByRole('table', { name: 'İletilemeyen mesajlar' });
    expect(screen.getByText("son 30 gün · 96 mesajın 17'si")).toBeTruthy();
    expect(within(messages).getAllByRole('row')[1]?.textContent).toBe('Kontör yetersizSMS20 Kas14');
    expect(screen.getByText('Bu görüntüleme denetim kaydına yazıldı.')).toBeTruthy();
  });

  it('Kullanım boş hâli; işaret yoksa şerit yok', async () => {
    renderApp(`/markalar/${brandId}?sekme=kullanim`, {
      brand: newBrandPatch,
      usage: emptyUsageFixture,
    });
    expect(await screen.findByRole('heading', { name: 'Henüz randevu yok' })).toBeTruthy();
    expect(screen.getByRole('heading', { name: 'İletilemeyen mesaj yok' })).toBeTruthy();
    expect(screen.getByText('IBAN girilmedi')).toBeTruthy();
    expect(screen.queryByText('Kullanıyor')).toBeNull();
    expect(screen.queryByRole('status')).toBeNull();
  });

  it('Kullanım: daha önce randevu almış marka sıfır haftaları görür', async () => {
    renderApp(`/markalar/${brandId}?sekme=kullanim`, { usage: emptyUsageFixture });
    const weeks = await screen.findByRole('region', { name: 'Haftalık randevu' });
    expect(within(weeks).getAllByText('· 0 online')).toHaveLength(8);
  });

  it('Kullanım hatasında tekrar dene şeridi', async () => {
    renderApp(`/markalar/${brandId}?sekme=kullanim`, {
      failures: { [`/api/v1/admin/brands/${brandId}/usage`]: 500 },
    });
    expect(await screen.findByRole('alert')).toBeTruthy();
  });

  it('Yönetici kontör ekler; neden ve miktar gönderilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp(`/markalar/${brandId}`, { ...admin, calls });
    await userEvent.click(await screen.findByRole('button', { name: 'Kontör ekle' }));
    const dialog = await screen.findByRole('dialog', { name: 'Kontör ekle' });
    await userEvent.click(within(dialog).getByRole('button', { name: 'Kontörü ekle' }));
    expect(await within(dialog).findByText('Nedeni en az 3 harfle yazın.')).toBeTruthy();
    await userEvent.type(within(dialog).getByLabelText('Kontör'), '500');
    await userEvent.type(within(dialog).getByLabelText('Neden'), 'Destek talebi #4821');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Kontörü ekle' }));
    expect(await screen.findByText('+500 kontör yazıldı. Bakiye 1.740.')).toBeTruthy();
    expect(calls[`/api/v1/admin/brands/${brandId}/credits`]?.[0]).toEqual({
      credits: 500,
      reason: 'Destek talebi #4821',
    });
  });

  it('Yönetici planı değiştirir (If-Match)', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp(`/markalar/${brandId}`, { ...admin, calls });
    await userEvent.click(await screen.findByRole('button', { name: 'Planı değiştir' }));
    const dialog = await screen.findByRole('dialog', { name: 'Planı değiştir' });
    await within(dialog).findByRole('option', { name: 'Salon Plus' });
    await userEvent.selectOptions(within(dialog).getByLabelText('Plan'), 'salon_plus');
    await userEvent.type(within(dialog).getByLabelText('Neden'), 'Şube sayısı arttı');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Planı değiştir' }));
    expect(await screen.findByText('Kuaför Defne artık Salon Plus planında.')).toBeTruthy();
    expect(calls[`/api/v1/admin/brands/${brandId}/plan`]?.[0]).toEqual({
      planCode: 'salon_plus',
      billingCycle: 'Monthly',
      reason: 'Şube sayısı arttı',
    });
    expect(calls[`POST /api/v1/admin/brands/${brandId}/plan If-Match`]?.[0]).toBe('W/"5120"');
  });

  it('plan sınırı aşılırsa nedeni yazar', async () => {
    renderApp(`/markalar/${brandId}`, { ...admin, planError: 'plan_limit_exceeded' });
    await userEvent.click(await screen.findByRole('button', { name: 'Planı değiştir' }));
    const dialog = await screen.findByRole('dialog', { name: 'Planı değiştir' });
    await within(dialog).findByRole('option', { name: 'Tekil' });
    await userEvent.selectOptions(within(dialog).getByLabelText('Plan'), 'solo');
    await userEvent.type(within(dialog).getByLabelText('Neden'), 'Küçülme');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Planı değiştir' }));
    expect(await within(dialog).findByText('6 etkin personel, plan sınırı 1.')).toBeTruthy();
  });
});

// Dilim 13 KK8, KK10, KK11 (PMarkaDetayYonetici, PMarkaDetayAskiyaAl, PMarkaDetayAskida, PMarkaDetayYenidenAc).
describe('markayı askıya alma', () => {
  const statusPath = `/api/v1/admin/brands/${brandId}/status`;
  const card = () => screen.findByRole('region', { name: 'Marka durumu' });

  it('Destek durumu görür, düğme kilitlidir', async () => {
    renderApp(`/markalar/${brandId}`);
    const button = within(await card()).getByRole('button', { name: 'Askıya al' });
    expect((button as HTMLButtonElement).disabled).toBe(true);
    expect(within(await card()).getByText('Açık')).toBeTruthy();
  });

  it('Yönetici askıya alır: etki yazılır, üç alan zorunludur, If-Match gider', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp(`/markalar/${brandId}`, { ...admin, calls });
    await userEvent.click(within(await card()).getByRole('button', { name: 'Askıya al' }));
    const dialog = await screen.findByRole('dialog', { name: 'Markayı askıya al' });
    expect(
      within(dialog).getByText(
        'Yaklaşan 18 randevu ve hatırlatmaları sürer. Onay veya kapora bekleyen 3 talep, süresi dolunca iptal olur. Abonelik süresi durur.',
      ),
    ).toBeTruthy();
    const submit = within(dialog).getByRole('button', { name: 'Askıya al' });
    await userEvent.click(submit);
    expect(await within(dialog).findByText('Bildirim durumunu seçin.')).toBeTruthy();
    expect(within(dialog).getByText('Notu en az 3 harfle yazın.')).toBeTruthy();
    expect(within(dialog).getByText('Nedeni en az 3 harfle yazın.')).toBeTruthy();
    expect(calls[statusPath]).toBeUndefined();

    await userEvent.click(within(dialog).getByRole('radio', { name: /Acil durum/ }));
    await userEvent.type(within(dialog).getByLabelText('Salona yazılacak not'), 'Bize yazın.');
    await userEvent.type(within(dialog).getByLabelText('İç neden'), 'Üç şikâyet');
    await userEvent.click(submit);
    expect(await screen.findByText('Marka askıya alındı')).toBeTruthy();
    expect(calls[statusPath]?.[0]).toEqual({
      status: 'Suspended',
      reason: 'Üç şikâyet',
      messageToBrand: 'Bize yazın.',
      noticeGiven: false,
    });
    expect(calls[`POST ${statusPath} If-Match`]?.[0]).toBe('W/"5120"');
    expect(within(await card()).getByText('Askıda')).toBeTruthy();
  });

  it('e-postası olmayan markada pencere telefonla aramayı söyler', async () => {
    renderApp(`/markalar/${brandId}`, { ...admin, brand: { hasBrandEmail: false } });
    await userEvent.click(within(await card()).getByRole('button', { name: 'Askıya al' }));
    expect(await screen.findByText(/İşletme e-postası kayıtlı değil/)).toBeTruthy();
  });

  it('askıdaki marka: şerit, kart ve özet; Yönetici yeniden açar', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp(`/markalar/${brandId}`, { ...admin, calls, brand: suspendedBrandPatch });
    expect(
      await screen.findByText(
        /Panel, OMVILA İşletme ve online rezervasyon 20 Kasım 14:10'dan beri kapalı\./,
      ),
    ).toBeTruthy();
    expect(within(await card()).getByText('20 Kas 14:10 · Kerem Öz')).toBeTruthy();
    expect(within(await card()).getByText('Önceden bildirildi')).toBeTruthy();
    expect(screen.getByText('Salon planı · 9 gün kaldı, süre durdu')).toBeTruthy();
    expect(screen.getByText('SMS · yalnız hatırlatma gider')).toBeTruthy();

    await userEvent.click(within(await card()).getByRole('button', { name: 'Yeniden aç' }));
    const dialog = await screen.findByRole('dialog', { name: 'Markayı yeniden aç' });
    expect(
      within(dialog).getByText(
        'Denemede yine 9 gün kalır. Askıdayken saati geçen 4 randevuyu salon işaretler; sahibe e-posta gider.',
      ),
    ).toBeTruthy();
    await userEvent.type(within(dialog).getByLabelText('İç neden'), 'Kaporalar iade edildi');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Yeniden aç' }));
    expect(await screen.findByText('Marka yeniden açıldı')).toBeTruthy();
    expect(calls[statusPath]?.[0]).toEqual({ status: 'Active', reason: 'Kaporalar iade edildi' });
    expect(within(await card()).getByText('Açık')).toBeTruthy();
  });

  it('eski sürüm: kayıt çakışması ve Yenile', async () => {
    renderApp(`/markalar/${brandId}`, {
      ...admin,
      brand: suspendedBrandPatch,
      statusError: 'concurrency_conflict',
    });
    await userEvent.click(within(await card()).getByRole('button', { name: 'Yeniden aç' }));
    const dialog = await screen.findByRole('dialog', { name: 'Markayı yeniden aç' });
    await userEvent.type(within(dialog).getByLabelText('İç neden'), 'Ödeme geldi');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Yeniden aç' }));
    expect(await within(dialog).findByText('Kayıt çakışması.')).toBeTruthy();
    expect(within(dialog).getByRole('button', { name: 'Yenile' })).toBeTruthy();
  });

  it('arşivdeki markada durum kartı yok', async () => {
    renderApp(`/markalar/${brandId}`, { ...admin, brand: { brandStatus: 'Archived' } });
    await screen.findByRole('region', { name: 'Marka bilgileri' });
    expect(screen.queryByRole('region', { name: 'Marka durumu' })).toBeNull();
  });
});

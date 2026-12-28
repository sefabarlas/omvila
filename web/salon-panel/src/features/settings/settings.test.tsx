import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { sessionFixture, staffPermissions } from '../../test/fake-api';
import { fakeCropImage, findCropDialog, saveCrop } from '../../test/fake-crop';
import { renderApp } from '../../test/render-app';

// jsdom'da canvas yok: kart çizimi shared/qr-card.test.ts'te.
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
// jsdom'da resim çözme ve canvas yok: kırpma G/Ç'si sahte (hesap shared/crop/cropMath.test.ts'te).
vi.mock('@/shared/crop/crop-image', () =>
  import('../../test/fake-crop').then((module) => module.fakeCropImage),
);

// Kural: dilim-01 kapsamı (Ayarlar: işletme bilgileri, randevu kuralları yalnız kayıt, rezervasyon sayfası),
// salon-paneli/AyarlarIsletme, Ayarlar, AyarlarRezervasyon; api-kurallari.md (If-Match, 412 "Kayıt çakışması · Yenile",
// 409 slug_unavailable); sureler-ve-ayarlar.md (seçenekler, kapora IBAN olmadan istenemez); roller-yetkiler.md.
afterEach(cleanup);

const save = () => userEvent.click(screen.getByRole('button', { name: 'Değişiklikleri kaydet' }));

describe('İşletme bilgileri', () => {
  it('Ayarlar ilk bölümü açar; yalnız yapılmış bölümler menüde; alanlar dolu', async () => {
    const { router } = renderApp('/ayarlar');
    expect(await screen.findByRole('textbox', { name: 'İşletme adı' })).toBeTruthy();
    expect(router.state.location.pathname).toBe('/ayarlar/isletme');
    const nav = screen.getByRole('navigation', { name: 'Ayar bölümleri' });
    expect(
      within(nav)
        .getAllByRole('link')
        .map((link) => link.textContent),
    ).toEqual([
      'İşletme bilgileri',
      'Şubeler ve saatler',
      'Randevu kuralları',
      'Rezervasyon sayfası',
      'Bildirimler ve SMS',
      'Kapora ve IBAN',
      'Sadakat kartı',
      'Roller ve yetkiler',
      'Abonelik ve fatura',
      'KVKK ve veri',
    ]);
    expect(
      within(nav).getByRole('link', { name: 'İşletme bilgileri' }).getAttribute('aria-current'),
    ).toBe('page');
    expect(screen.getByRole<HTMLInputElement>('textbox', { name: 'İşletme adı' }).value).toBe(
      'Kuaför Defne',
    );
    expect(screen.getByRole<HTMLInputElement>('textbox', { name: 'İşletme telefonu' }).value).toBe(
      '0216 345 12 12',
    );
    expect(screen.getByRole<HTMLSelectElement>('combobox', { name: 'Kategori' }).value).toBe(
      'hair_salon',
    );
  });

  it('kaydet: sürümle (If-Match) gönderilir, boş alan null olur, onay bildirimi', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls });
    const name = await screen.findByRole('textbox', { name: 'İşletme adı' });
    await userEvent.clear(name);
    await userEvent.type(name, 'Kuaför Defne Kadıköy');
    await userEvent.type(screen.getByRole('textbox', { name: 'E-posta' }), 'merhaba@ornek.com');
    await save();
    expect(await screen.findByText('Değişiklikler kaydedildi')).toBeTruthy();
    expect(calls['PATCH /api/v1/manage/brand If-Match']).toEqual(['7']);
    expect(calls['/api/v1/manage/brand']?.[0]).toEqual({
      name: 'Kuaför Defne Kadıköy',
      industryCode: 'hair_salon',
      shortDescription: null,
      phone: '0216 345 12 12',
      email: 'merhaba@ornek.com',
      instagram: '@kuafordefne',
      website: null,
      legalName: null,
      taxOffice: null,
      taxNumber: null,
    });
  });

  // Kural: dilim-14 kabul kriteri 1 (tür işletme bilgilerinden de değişir).
  it('kategori yeni türe çevrilip kaydedilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls });
    await userEvent.selectOptions(
      await screen.findByRole('combobox', { name: 'Kategori' }),
      'Fotoğraf stüdyosu',
    );
    await save();
    expect(await screen.findByText('Değişiklikler kaydedildi')).toBeTruthy();
    expect(calls['/api/v1/manage/brand']?.[0]).toMatchObject({ industryCode: 'photography' });
  });

  it('kısa ad ve hatalı e-posta gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls });
    const name = await screen.findByRole('textbox', { name: 'İşletme adı' });
    await userEvent.clear(name);
    await userEvent.type(name, 'K');
    await userEvent.type(screen.getByRole('textbox', { name: 'E-posta' }), 'merhaba');
    await save();
    expect(await screen.findByText('İşletme adı en az 2 karakter olmalı.')).toBeTruthy();
    expect(screen.getByText('E-posta adresini kontrol edin: ad@alan.com')).toBeTruthy();
    expect(calls['/api/v1/manage/brand']).toBeUndefined();
  });

  it('sunucu telefonu reddederse alanın altında yazar', async () => {
    renderApp('/ayarlar/isletme', { saveError: 'validation_failed:phone' });
    await screen.findByRole('textbox', { name: 'İşletme adı' });
    await save();
    expect(await screen.findByText('Telefon numarasını kontrol edin: 0216 345 12 12')).toBeTruthy();
  });

  it('412: "Kayıt çakışması" şeridi, Yenile ile kalkar', async () => {
    renderApp('/ayarlar/isletme', { saveError: 'concurrency_conflict' });
    await screen.findByRole('textbox', { name: 'İşletme adı' });
    await save();
    expect(await screen.findByText('Kayıt çakışması')).toBeTruthy();
    await userEvent.click(screen.getByRole('button', { name: 'Yenile' }));
    expect(screen.queryByText('Kayıt çakışması')).toBeNull();
  });

  it('logo: dosya seçilince sürümle yüklenir, önizleme logoyu gösterir (T-159)', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls });
    await screen.findByRole('textbox', { name: 'İşletme adı' });
    expect(screen.queryByRole('img', { name: 'Logo' })).toBeNull();
    const file = new File(['png'], 'logo.png', { type: 'image/png' });
    await userEvent.upload(screen.getByLabelText('Logo dosyası'), file);
    // Önce kare kırpma (LogoKirp; T-159 (7)); Kaydet PNG yükler.
    await findCropDialog('Logoyu kırpın');
    expect(calls['PUT /api/v1/manage/brand/logo If-Match']).toBeUndefined();
    await saveCrop('Logoyu kırpın');
    expect(await screen.findByText('Logo kaydedildi')).toBeTruthy();
    expect(fakeCropImage.renderCrop.mock.lastCall?.[2]).toBe('logo');
    expect(calls['PUT /api/v1/manage/brand/logo If-Match']).toEqual(['7']);
    expect(screen.getByRole('img', { name: 'Logo' }).getAttribute('src')).toContain('brand-logos/');
  });

  it('logo: Vazgeç ve Esc kırpma penceresini kapatır, yüklenmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls });
    await screen.findByRole('textbox', { name: 'İşletme adı' });
    const input = screen.getByLabelText('Logo dosyası');
    await userEvent.upload(input, new File(['png'], 'logo.png', { type: 'image/png' }));
    const dialog = await findCropDialog('Logoyu kırpın');
    expect(within(dialog).getByRole('button', { name: 'Yakınlaştır' })).toBeTruthy();
    await userEvent.click(within(dialog).getByRole('button', { name: 'Vazgeç' }));
    expect(screen.queryByRole('dialog', { name: 'Logoyu kırpın' })).toBeNull();
    await userEvent.upload(input, new File(['png'], 'logo.png', { type: 'image/png' }));
    await findCropDialog('Logoyu kırpın');
    await userEvent.keyboard('{Escape}');
    await waitFor(() => {
      expect(screen.queryByRole('dialog', { name: 'Logoyu kırpın' })).toBeNull();
    });
    expect(calls['PUT /api/v1/manage/brand/logo If-Match']).toBeUndefined();
  });

  it('logo yokken yalnız Logo yükle görünür', async () => {
    renderApp('/ayarlar/isletme');
    expect(await screen.findByRole('button', { name: 'Logo yükle' })).toBeTruthy();
    expect(screen.queryByRole('button', { name: 'Kaldır' })).toBeNull();
  });

  it('logo varken Logoyu değiştir ve Kaldır; Kaldır sürümle siler, baş harfler döner', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { brandLogo: true, calls });
    expect((await screen.findByRole('img', { name: 'Logo' })).getAttribute('src')).toContain(
      'brand-logos/',
    );
    expect(screen.getByRole('button', { name: 'Logoyu değiştir' })).toBeTruthy();
    await userEvent.click(screen.getByRole('button', { name: 'Kaldır' }));
    expect(await screen.findByText('Logo kaldırıldı')).toBeTruthy();
    expect(calls['DELETE /api/v1/manage/brand/logo If-Match']).toEqual(['7']);
    expect(screen.queryByRole('img', { name: 'Logo' })).toBeNull();
    expect(screen.getByRole('button', { name: 'Logo yükle' })).toBeTruthy();
  });

  it('logo kaldırırken 412 gelirse Kayıt çakışması şeridi çıkar', async () => {
    renderApp('/ayarlar/isletme', { brandLogo: true, saveError: 'concurrency_conflict' });
    await userEvent.click(await screen.findByRole('button', { name: 'Kaldır' }));
    expect(await screen.findByText('Kayıt çakışması')).toBeTruthy();
  });

  it('logo: PNG/JPG olmayan veya 2 MB üstü dosya gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/isletme', { calls });
    await screen.findByRole('textbox', { name: 'İşletme adı' });
    const input = screen.getByLabelText('Logo dosyası');
    await userEvent.upload(input, new File(['gif'], 'logo.gif', { type: 'image/gif' }), {
      applyAccept: false,
    });
    expect(await screen.findByText('Logo PNG veya JPG olmalı.')).toBeTruthy();
    const big = new File([new Uint8Array(2 * 1024 * 1024 + 1)], 'logo.png', { type: 'image/png' });
    await userEvent.upload(input, big);
    expect(await screen.findByText('Logo en fazla 2 MB olabilir.')).toBeTruthy();
    expect(calls['/api/v1/manage/brand/logo']).toBeUndefined();
  });

  it('logo: sunucu küçük resmi reddederse altında yazar', async () => {
    renderApp('/ayarlar/isletme', { saveError: 'validation_failed:logo' });
    await screen.findByRole('textbox', { name: 'İşletme adı' });
    await userEvent.upload(
      screen.getByLabelText('Logo dosyası'),
      new File(['png'], 'logo.png', { type: 'image/png' }),
    );
    await saveCrop('Logoyu kırpın');
    expect(await screen.findByText('Logo en az 400 × 400 piksel olmalı.')).toBeTruthy();
  });

  it('ayar izni olmayan personel 403 görür', async () => {
    renderApp('/ayarlar/isletme', {
      session: sessionFixture({
        permissions: staffPermissions,
        membership: { role: 'Staff', branchIds: [], staffId: null },
      }),
    });
    expect(
      await screen.findByRole('heading', { level: 1, name: 'Bu sayfayı görme yetkiniz yok' }),
    ).toBeTruthy();
  });
});

describe('Randevu kuralları', () => {
  it('onay kapalıyken yanıt süresi pasif; açıp kaydedince ekranda olmayan alanlar korunur', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/randevu-kurallari', { calls, depositAvailable: true });
    const timeout = await screen.findByRole<HTMLSelectElement>('combobox', {
      name: 'Yanıt süresi',
    });
    expect(timeout.disabled).toBe(true);
    expect(timeout.selectedOptions[0]?.textContent).toBe('2 saat (önerilen)');
    await userEvent.click(screen.getByRole('switch', { name: 'Randevular onayımla kesinleşsin' }));
    expect(timeout.disabled).toBe(false);
    await userEvent.selectOptions(timeout, '240');
    await userEvent.selectOptions(
      screen.getByRole('combobox', { name: 'Ücretsiz iptal süresi' }),
      '48',
    );
    await save();
    expect(await screen.findByText('Değişiklikler kaydedildi')).toBeTruthy();
    expect(calls['PUT /api/v1/manage/brand/settings If-Match']).toEqual(['3']);
    const body = calls['/api/v1/manage/brand/settings']?.[0] as Record<string, unknown>;
    expect(body).toMatchObject({
      requiresApproval: true,
      approvalTimeoutMinutes: 240,
      cancellationCutoffHours: 48,
      minNoticeMinutes: 60,
      reminderOffsetsMinutes: [1440, 120],
      depositPolicy: 'RiskyCustomersOnly',
    });
    expect(body).not.toHaveProperty('depositAvailable');
    expect(body).not.toHaveProperty('version');
  });

  it('IBAN yoksa kapora seçenekleri pasif ve nedeni yazar; kayıtlı değer gönderilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/randevu-kurallari', { calls });
    expect(await screen.findByText('Kapora IBAN’ı tanımlı değil.')).toBeTruthy();
    expect(
      screen.getByRole<HTMLSelectElement>('combobox', { name: 'Kapora istenecek durumlar' })
        .disabled,
    ).toBe(true);
    await save();
    await screen.findByText('Değişiklikler kaydedildi');
    expect(calls['/api/v1/manage/brand/settings']?.[0]).toMatchObject({
      depositPolicy: 'RiskyCustomersOnly',
      riskyCustomerNoShowThreshold: 2,
      approvalTimeoutMinutes: 120,
    });
  });
});

describe('Rezervasyon sayfası', () => {
  it('bağlantı adı, kapak rengi ve fiyat; kaydedince yeni bağlantı üstte', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/rezervasyon', { calls });
    const slug = await screen.findByRole('textbox', { name: 'Bağlantı adı' });
    expect(screen.getAllByText('omvila.com/kuafor-defne').length).toBeGreaterThan(0);
    expect(
      within(screen.getByRole('region', { name: 'Görünüm' })).getByRole<HTMLInputElement>('radio', {
        name: 'Petrol',
      }).checked,
    ).toBe(true);
    await userEvent.clear(slug);
    await userEvent.type(slug, 'defne-kadikoy');
    await userEvent.click(screen.getByRole('radio', { name: 'Mercan' }));
    await userEvent.click(screen.getByRole('switch', { name: 'Fiyatları göster' }));
    await save();
    expect(await screen.findByText('Değişiklikler kaydedildi')).toBeTruthy();
    expect(calls['/api/v1/manage/brand/booking-page']?.[0]).toEqual({
      slug: 'defne-kadikoy',
      coverColor: 'mercan',
      showReviews: true,
      showPrices: false,
      preAppointmentNote: null,
    });
    expect((await screen.findAllByText('omvila.com/defne-kadikoy')).length).toBeGreaterThan(0);
  });

  // Kural: T-41 (8), bildirim-dagitim/BaglantiKiti ("QR kartı indir" Ayarlar → Rezervasyon sayfasında).
  it('"QR kartı indir" bağlantının QR kartını indirir', async () => {
    renderApp('/ayarlar/rezervasyon');
    await userEvent.click(await screen.findByRole('button', { name: 'QR kartı indir' }));
    await waitFor(() => {
      expect(qr.download).toHaveBeenCalledWith(expect.any(Blob), 'kuafor-defne-qr-kart.png');
    });
    expect(qr.render).toHaveBeenCalledWith('https://omvila.com/kuafor-defne', expect.any(String));
  });

  // Kural: T-40, bildirim-dagitim/BaglantiKiti ("Hikâye görseli" Ayarlar → Rezervasyon sayfasında), Hikaye.
  it('"Hikâye görseli indir" bağlantının hikâye görselini indirir', async () => {
    renderApp('/ayarlar/rezervasyon');
    await userEvent.click(await screen.findByRole('button', { name: 'Hikâye görseli indir' }));
    await waitFor(() => {
      expect(qr.download).toHaveBeenCalledWith(expect.any(Blob), 'kuafor-defne-hikaye.png');
    });
    expect(story.render).toHaveBeenCalledWith(
      'https://omvila.com/kuafor-defne',
      expect.any(String),
      'Merkez',
    );
  });

  // Kural: salon-paneli/AyarlarRezervasyon "Sitenize randevu butonu" (yol haritası C5). Kod salonun kendi
  // bağlantısına giden düz bir bağlantıdır; renk ve yazı kaydedilmez (istek gitmez).
  it('site butonu kodu bağlantıyı, seçilen rengi ve yazıyı taşır; kopyalanır, kaydedilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    const writeText = vi.fn(() => Promise.resolve());
    Object.defineProperty(navigator, 'clipboard', { value: { writeText }, configurable: true });
    document.documentElement.style.setProperty('--metin', '#151816');
    renderApp('/ayarlar/rezervasyon', { calls });
    const card = await screen.findByRole('region', { name: 'Sitenize randevu butonu' });
    const code = () => within(card).getByLabelText('Kod').textContent;
    expect(code()).toContain(
      '<a href="https://omvila.com/kuafor-defne" target="_blank" rel="noopener"',
    );
    expect(code()).toContain('Online randevu al</a>');

    await userEvent.click(within(card).getByRole('radio', { name: 'Siyah' }));
    expect(code()).toContain('background:#151816;');
    const label = within(card).getByRole('textbox', { name: 'Buton yazısı' });
    await userEvent.clear(label);
    await userEvent.type(label, 'Randevu al');
    expect(code()).toContain('Randevu al</a>');
    expect(within(card).getByRole('link', { name: 'Randevu al' }).getAttribute('href')).toBe(
      'https://omvila.com/kuafor-defne',
    );

    await userEvent.click(within(card).getByRole('button', { name: 'Kodu kopyala' }));
    expect(writeText).toHaveBeenCalledWith(code());
    expect(await screen.findByText('Kod kopyalandı')).toBeTruthy();
    expect(calls['/api/v1/manage/brand/booking-page']).toBeUndefined();
    document.documentElement.removeAttribute('style');
  });

  it('geçersiz bağlantı adı gönderilmez; alınmış ad alanın altında yazar', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/ayarlar/rezervasyon', { calls, saveError: 'slug_unavailable' });
    const slug = await screen.findByRole('textbox', { name: 'Bağlantı adı' });
    await userEvent.clear(slug);
    await userEvent.type(slug, 'Defne K');
    await save();
    expect(
      await screen.findByText('Küçük harf, rakam ve tire kullanın; 3–60 karakter.'),
    ).toBeTruthy();
    expect(calls['/api/v1/manage/brand/booking-page']).toBeUndefined();
    await userEvent.clear(slug);
    await userEvent.type(slug, 'panel');
    await save();
    expect(await screen.findByText('Bu bağlantı adı kullanılamıyor.')).toBeTruthy();
  });
});

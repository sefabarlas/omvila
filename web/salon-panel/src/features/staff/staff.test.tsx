import { personelRenkleri } from '@omvila/design-tokens';
import { cleanup, screen, waitFor, within } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { afterEach, describe, expect, it, vi } from 'vitest';
import {
  branchId,
  ownerPermissions,
  secondBranchId,
  sessionFixture,
  staffPermissions,
} from '../../test/fake-api';
import { calendarDate } from '../../test/fake-calendar';
import { fakeCropImage, fakeCropState, findCropDialog, saveCrop } from '../../test/fake-crop';
import { renderApp } from '../../test/render-app';

// Kural: dilim-01 kabul kriteri 10 (Deniz Kara telefonla eklenir, davet), 11 (Keratin 75 dk özel, ek ücret),
// 12 (Defne'ye 2–4 Aralık yıllık izin; etkilenen randevu yok), § Alan kuralları (Staff adımı: "tek başıma çalışıyorum"),
// salon-paneli/Personel, PersonelBos, PersonelEkle, IzinEkle.
afterEach(cleanup);

// jsdom'da resim çözme ve canvas yok: kırpma G/Ç'si sahte (hesap shared/crop/cropMath.test.ts'te).
vi.mock('@/shared/crop/crop-image', () =>
  import('../../test/fake-crop').then((module) => module.fakeCropImage),
);

const defne = '0193a8f0-0000-7000-8000-0000000000c1';

describe('ekip boşken', () => {
  it('sahibin satırı ve davet; "tek başıma çalışıyorum" kurulum adımını bildirir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls, onlyOwner: true });
    expect(await screen.findByRole('heading', { name: 'Ekibinizi ekleyin' })).toBeTruthy();
    expect(screen.getByText('1 kişi · Merkez')).toBeTruthy();
    const table = screen.getByRole('table', { name: 'Personel' });
    expect(within(table).getByText('(siz)')).toBeTruthy();
    expect(within(table).getByText('İşletme sahibi')).toBeTruthy();
    await userEvent.click(screen.getByRole('button', { name: 'Tek başıma çalışıyorum' }));
    expect(await screen.findByText('Kurulumda ekip adımı tamamlandı')).toBeTruthy();
    expect(calls['/api/v1/manage/onboarding/events']).toEqual([{ event: 'SoloConfirmed' }]);
  });

  it('personel izni olmayan kullanıcı 403 görür', async () => {
    renderApp('/personel', {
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

describe('ekip', () => {
  it('kartlar; seçili kişinin saatleri, verdiği hizmetler (özel süre, ek ücret) ve primi', async () => {
    renderApp('/personel', { withServices: true });
    const cards = await screen.findByRole('list', { name: 'Personel' });
    expect(within(cards).getAllByRole('button', { pressed: false })).toHaveLength(2);
    expect(
      within(cards)
        .getByRole('button', { name: /Defne Kaya/ })
        .getAttribute('aria-pressed'),
    ).toBe('true');
    expect(
      await screen.findByRole('heading', { name: 'Defne Kaya · çalışma saatleri' }),
    ).toBeTruthy();
    expect(screen.getByLabelText<HTMLInputElement>('Salı 2. aralık başlangıç').value).toBe('13:45');
    const services = screen.getByRole('region', { name: 'Verdiği hizmetler' });
    expect(within(services).getByText('1 sa 15 dk (özel)')).toBeTruthy();
    expect(within(services).getByText('+200 ₺')).toBeTruthy();
    expect(screen.getByText('%24')).toBeTruthy();
  });

  // Kural: T-44 (1), T-120 (6)(7); bento kuralı (değer yoksa "—"). Bu hafta = bu haftanın tamamlanan randevuları ve
  // bu ay prim (manageGetCommissionReport), doluluk = haftalık personel doluluğu (manageGetOverview).
  it('kart istatistikleri rapor uçlarından dolar; etiket üstte, değer altta', async () => {
    renderApp('/personel', { withServices: true });
    const cards = await screen.findByRole('list', { name: 'Personel' });
    const defneCard = within(cards).getByRole('button', { name: /Defne Kaya/ });
    expect(await within(defneCard).findByText('38')).toBeTruthy();
    expect(await within(defneCard).findByText('%86')).toBeTruthy();
    expect(await within(defneCard).findByText('5.832 ₺')).toBeTruthy();
    const metric = within(defneCard).getByText('Doluluk').parentElement;
    expect(metric?.textContent).toBe('Doluluk%86');
  });

  it('rapor ve prim izni yoksa kart istatistikleri "—"', async () => {
    renderApp('/personel', {
      withServices: true,
      session: sessionFixture({
        permissions: ownerPermissions.filter((p) => p !== 'report.view' && p !== 'commission.view'),
      }),
    });
    const cards = await screen.findByRole('list', { name: 'Personel' });
    const defneCard = within(cards).getByRole('button', { name: /Defne Kaya/ });
    expect(within(defneCard).getAllByText('—')).toHaveLength(3);
  });

  it('saatler kartında takvim rengi görünür; kartın altında başıboş çalışma özeti yok', async () => {
    renderApp('/personel', { withServices: true });
    const hours = await screen.findByRole('region', { name: 'Defne Kaya · çalışma saatleri' });
    expect(within(hours).getByText('Takvim rengi')).toBeTruthy();
    expect(screen.queryByText(/^Çalışma:/)).toBeNull();
  });

  it('verdiği hizmet yoksa boş hâl ve hizmet seçme eylemi', async () => {
    renderApp('/personel');
    const panel = await screen.findByRole('region', { name: 'Verdiği hizmetler' });
    expect(within(panel).getByRole('heading', { name: 'Henüz hizmet seçilmedi' })).toBeTruthy();
    await userEvent.click(within(panel).getByRole('button', { name: 'Hizmet seç' }));
    expect(await screen.findByRole('dialog', { name: 'Verdiği hizmetler' })).toBeTruthy();
  });

  it('saatler kişinin şube saatine sürümle kaydedilir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls, withServices: true });
    await screen.findByRole('heading', { name: 'Defne Kaya · çalışma saatleri' });
    await userEvent.click(screen.getByRole('switch', { name: 'Cumartesi açık' }));
    await userEvent.click(screen.getByRole('button', { name: 'Saatleri kaydet' }));
    expect(await screen.findByText('Saatler kaydedildi')).toBeTruthy();
    const path = `/api/v1/manage/staff/${defne}/branches/${branchId}/working-hours`;
    expect(calls[`PUT ${path} If-Match`]).toEqual(['6']);
    expect(
      (calls[path]?.[0] as { days: { dayOfWeek: number }[] }).days.map((d) => d.dayOfWeek),
    ).toEqual([2, 3, 4, 5, 6]);
  });

  it('verdiği hizmetler: özel süre ve ek ücret kaydedilir (kabul kriteri 11)', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls, withServices: true });
    const panel = await screen.findByRole('region', { name: 'Verdiği hizmetler' });
    await userEvent.click(within(panel).getByRole('button', { name: 'Düzenle' }));
    const dialog = await screen.findByRole('dialog', { name: 'Verdiği hizmetler' });
    expect(
      within(dialog).getByRole<HTMLInputElement>('textbox', { name: 'Keratin özel süre' }).value,
    ).toBe('75');
    await userEvent.type(
      within(dialog).getByRole('textbox', { name: 'Saç kesimi ek ücret' }),
      '300',
    );
    await userEvent.click(within(dialog).getByRole('button', { name: 'Hizmetleri kaydet' }));
    expect(await screen.findByText('Hizmetler kaydedildi')).toBeTruthy();
    const path = `/api/v1/manage/staff/${defne}/services`;
    expect(calls[`PUT ${path} If-Match`]).toEqual(['7']);
    expect(calls[path]?.[0]).toEqual({
      items: [
        {
          serviceId: '0193a8f0-0000-7000-8000-0000000000f1',
          durationOverrideMinutes: null,
          surcharge: { amountMinor: 30000, currency: 'TRY' },
        },
        {
          serviceId: '0193a8f0-0000-7000-8000-0000000000f2',
          durationOverrideMinutes: 75,
          surcharge: { amountMinor: 20000, currency: 'TRY' },
        },
      ],
    });
  });

  it('personel ekle: telefonla davet (kabul kriteri 10)', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', {
      calls,
      withServices: true,
      session: sessionFixture({ smsCredits: { balance: 500, isLow: false } }),
    });
    await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(screen.getByRole('button', { name: 'Personel ekle' }));
    const drawer = await screen.findByRole('dialog', { name: 'Personel ekle' });
    await userEvent.type(within(drawer).getByRole('textbox', { name: 'Ad soyad' }), 'Deniz Kara');
    await userEvent.type(
      within(drawer).getByRole('textbox', { name: 'Cep telefonu' }),
      '0538 274 19 05',
    );
    await userEvent.type(within(drawer).getByRole('textbox', { name: 'Unvan' }), 'Renk uzmanı');
    await userEvent.click(within(drawer).getByRole('checkbox', { name: /Saç kesimi/ }));
    expect(within(drawer).getByRole('switch', { name: /Davet SMS'i gönder/ })).toBeTruthy();
    await userEvent.click(within(drawer).getByRole('button', { name: 'Personeli ekle' }));
    expect(await screen.findByText('Deniz Kara eklendi')).toBeTruthy();
    expect(screen.getByText("Davet SMS'i gönderildi.")).toBeTruthy();
    expect(calls['/api/v1/manage/staff']?.[0]).toEqual({
      fullName: 'Deniz Kara',
      phone: '0538 274 19 05',
      title: 'Renk uzmanı',
      role: 'Staff',
      calendarColor: personelRenkleri[0],
      branchIds: [branchId],
      services: [{ serviceId: '0193a8f0-0000-7000-8000-0000000000f1' }],
      copyBranchWorkingHours: true,
      serviceCommissionPercent: 0,
      isBookableOnline: true,
      sendInvite: true,
    });
  });

  // Kural: salon-paneli/PersonelEkle (yan panel 600 px; şube altında çalışma günleri; saat seçiminde ilk şubenin adı ve
  // diğer şubelerin saatleri için alt bilgi; hizmet primi "%22"), kararlar 1 Ara 2026.
  it('çok şubede şube günleri, saat etiketi ilk şubenin adıyla, diğer şubeler için not', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', {
      calls,
      withServices: true,
      session: sessionFixture({
        branches: [
          { id: branchId, name: 'Kadıköy' },
          { id: secondBranchId, name: 'Nişantaşı' },
        ],
      }),
    });
    await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(screen.getByRole('button', { name: 'Personel ekle' }));
    const drawer = await screen.findByRole('dialog', { name: 'Personel ekle' });
    expect(drawer.className).toContain('drawerLg');
    expect(await within(drawer).findByText('Sal, Cmt')).toBeTruthy();
    expect(await within(drawer).findByText('Pazartesi')).toBeTruthy();
    expect(within(drawer).getByRole('combobox', { name: 'Kadıköy çalışma saatleri' })).toBeTruthy();
    expect(within(drawer).queryByText(/saatleri kaydettikten sonra/)).toBeNull();
    await userEvent.click(within(drawer).getByRole('checkbox', { name: /Nişantaşı/ }));
    expect(within(drawer).getByText('Nişantaşı saatleri kaydettikten sonra')).toBeTruthy();
    const commission = within(drawer).getByRole('textbox', { name: 'Hizmet primi' });
    expect(commission.previousElementSibling?.textContent).toBe('%');
    await userEvent.type(commission, '22');
    await userEvent.type(within(drawer).getByRole('textbox', { name: 'Ad soyad' }), 'Deniz Kara');
    await userEvent.click(within(drawer).getByRole('button', { name: 'Personeli ekle' }));
    expect(await screen.findByText('Deniz Kara eklendi')).toBeTruthy();
    expect(calls['/api/v1/manage/staff']?.[0]).toMatchObject({
      branchIds: [branchId, secondBranchId],
      serviceCommissionPercent: 22,
    });
  });

  // Kural: bildirimler.md § Kontör (bakiye yetersizse SMS Skipped); issue #182, acik-sorular.md T-136.
  async function addWithInvite() {
    await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(screen.getByRole('button', { name: 'Personel ekle' }));
    const drawer = await screen.findByRole('dialog', { name: 'Personel ekle' });
    await userEvent.type(within(drawer).getByRole('textbox', { name: 'Ad soyad' }), 'Deniz Kara');
    await userEvent.type(
      within(drawer).getByRole('textbox', { name: 'Cep telefonu' }),
      '0538 274 19 05',
    );
    await userEvent.click(within(drawer).getByRole('button', { name: 'Personeli ekle' }));
    expect(await screen.findByText('Deniz Kara eklendi')).toBeTruthy();
  }

  it("kontör bitmişse davet SMS'inin gönderilmediğini söyler", async () => {
    renderApp('/personel', {
      withServices: true,
      session: sessionFixture({ smsCredits: { balance: 0, isLow: true } }),
    });
    await addWithInvite();
    expect(
      screen.getByText("Mesaj kontörünüz bittiği için davet SMS'i gönderilmedi."),
    ).toBeTruthy();
    expect(screen.queryByText("Davet SMS'i gönderildi.")).toBeNull();
  });

  it('kontörü göremeyen rolde "gönderildi" demez', async () => {
    renderApp('/personel', { withServices: true });
    await addWithInvite();
    expect(screen.getByText("Davet SMS'i sıraya alındı.")).toBeTruthy();
    expect(screen.queryByText("Davet SMS'i gönderildi.")).toBeNull();
  });

  it('geçersiz telefon gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls, withServices: true });
    await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(screen.getByRole('button', { name: 'Personel ekle' }));
    const drawer = await screen.findByRole('dialog', { name: 'Personel ekle' });
    await userEvent.type(within(drawer).getByRole('textbox', { name: 'Ad soyad' }), 'Deniz Kara');
    await userEvent.type(
      within(drawer).getByRole('textbox', { name: 'Cep telefonu' }),
      '0216 330 40 40',
    );
    await userEvent.click(within(drawer).getByRole('button', { name: 'Personeli ekle' }));
    expect(
      await within(drawer).findByText('Cep telefonu 10 haneli olmalı: 0538 274 19 05'),
    ).toBeTruthy();
    expect(calls['/api/v1/manage/staff']).toBeUndefined();
  });
});

describe('izin', () => {
  it("Defne'ye 2–4 Aralık yıllık izin (kabul kriteri 12)", async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls, withServices: true });
    await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(screen.getByRole('button', { name: 'İzin ve tatil' }));
    const dialog = await screen.findByRole('dialog', { name: 'İzin veya tatil ekle' });
    await userEvent.type(within(dialog).getByLabelText('Başlangıç'), '2026-12-02');
    await userEvent.type(within(dialog).getByLabelText('Bitiş'), '2026-12-04');
    await userEvent.click(within(dialog).getByRole('button', { name: 'İzni kaydet' }));
    expect(await screen.findByText('İzin eklendi')).toBeTruthy();
    expect(calls[`/api/v1/manage/staff/${defne}/time-off`]?.[0]).toEqual({
      type: 'Leave',
      isAllDay: true,
      fromDate: '2026-12-02',
      toDate: '2026-12-04',
      note: null,
    });
  });

  it('saatli izin UTC olur; başka şubede etkilenen randevular kayıttan sonra, bağlantıyla', async () => {
    const calls: Record<string, unknown[]> = {};
    const { router } = renderApp('/personel', {
      calls,
      withServices: true,
      affectedAppointments: 5,
    });
    await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(screen.getByRole('button', { name: 'İzin ve tatil' }));
    const dialog = await screen.findByRole('dialog', { name: 'İzin veya tatil ekle' });
    await userEvent.click(within(dialog).getByRole('switch', { name: 'Tüm gün' }));
    await userEvent.type(within(dialog).getByLabelText('Tarih'), '2026-12-02');
    await userEvent.type(within(dialog).getByLabelText('Başlangıç saati'), '14:00');
    await userEvent.type(within(dialog).getByLabelText('Bitiş saati'), '16:00');
    await userEvent.click(within(dialog).getByRole('button', { name: 'İzni kaydet' }));
    expect(
      await within(dialog).findByText("Bu tarihlerde Defne Kaya'nın 5 randevusu var."),
    ).toBeTruthy();
    expect(calls[`/api/v1/manage/staff/${defne}/time-off`]?.[0]).toMatchObject({
      isAllDay: false,
      startUtc: '2026-12-02T11:00:00.000Z',
      endUtc: '2026-12-02T13:00:00.000Z',
    });
    await userEvent.click(within(dialog).getByRole('button', { name: 'Randevulara bak' }));
    await waitFor(() => {
      expect(router.state.location.pathname).toBe('/takvim');
    });
    expect(router.state.location.search).toEqual({
      tarih: '2026-12-02',
      gorunum: 'hafta',
      personel: defne,
    });
  });

  // Kural: salon-paneli/IzinEkle: uyarı kaydetmeden önce, buton "İzni kaydet ve randevulara bak"; çok şubede
  // "İzin her iki şubede de geçerlidir." (kararlar 1 Ara 2026).
  it('seçili şubede etkilenen randevu varsa uyarı kayıttan önce; kayıt kişinin haftasına götürür', async () => {
    const { router } = renderApp('/personel', {
      withServices: true,
      affectedAppointments: 2,
      session: sessionFixture({
        branches: [
          { id: branchId, name: 'Kadıköy' },
          { id: secondBranchId, name: 'Nişantaşı' },
        ],
      }),
    });
    await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(screen.getByRole('button', { name: 'İzin ve tatil' }));
    const dialog = await screen.findByRole('dialog', { name: 'İzin veya tatil ekle' });
    await userEvent.type(within(dialog).getByLabelText('Başlangıç'), calendarDate);
    expect(
      await within(dialog).findByText(/^Bu tarihlerde Defne Kaya'nın \d+ randevusu var\.$/),
    ).toBeTruthy();
    expect(within(dialog).getByText(/İzin her iki şubede de geçerlidir\./)).toBeTruthy();
    await userEvent.click(
      within(dialog).getByRole('button', { name: 'İzni kaydet ve randevulara bak' }),
    );
    expect(await screen.findByText('İzin eklendi')).toBeTruthy();
    await waitFor(() => {
      expect(router.state.location.pathname).toBe('/takvim');
    });
    expect(router.state.location.search).toMatchObject({ gorunum: 'hafta', personel: defne });
  });

  it('tek şubede şube cümlesi yazılmaz', async () => {
    renderApp('/personel', { withServices: true });
    await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(screen.getByRole('button', { name: 'İzin ve tatil' }));
    const dialog = await screen.findByRole('dialog', { name: 'İzin veya tatil ekle' });
    await userEvent.type(within(dialog).getByLabelText('Başlangıç'), calendarDate);
    expect(await within(dialog).findByText(/randevusu var\.$/)).toBeTruthy();
    expect(within(dialog).queryByText(/şubede/)).toBeNull();
  });
});

describe('personel fotoğrafı (T-160)', () => {
  it('seçili kartta kamera düğmesi; dosya seçilince sürümle yüklenir, avatar fotoğrafı gösterir', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls });
    const cards = await screen.findByRole('list', { name: 'Personel' });
    const button = await within(cards).findByRole('button', { name: 'Fotoğraf yükle' });
    expect(within(cards).getAllByRole('button', { name: 'Fotoğraf yükle' })).toHaveLength(1);
    await waitFor(() => {
      expect(button.hasAttribute('disabled')).toBe(false);
    });
    await userEvent.upload(
      screen.getByLabelText('Defne Kaya için fotoğraf dosyası'),
      new File(['jpg'], 'defne.jpg', { type: 'image/jpeg' }),
    );
    // Dosya önce kare kırpma penceresinde açılır; Kaydet'e kadar yüklenmez (FotografKirp; T-160 (9)).
    await findCropDialog('Fotoğrafı kırpın');
    expect(calls[`PUT /api/v1/manage/staff/${defne}/photo If-Match`]).toBeUndefined();
    await saveCrop('Fotoğrafı kırpın');
    expect(await screen.findByText('Fotoğraf kaydedildi')).toBeTruthy();
    expect(calls[`PUT /api/v1/manage/staff/${defne}/photo If-Match`]).toEqual(['7']);
    expect(screen.queryByRole('dialog', { name: 'Fotoğrafı kırpın' })).toBeNull();
    // 800 px kare kaynak: büyütme yok, JPEG.
    const [, result, mode] = fakeCropImage.renderCrop.mock.lastCall ?? [];
    expect(result?.outputEdge).toBe(800);
    expect(mode).toBe('photo');
    expect(await within(cards).findByRole('button', { name: 'Fotoğrafı kaldır' })).toBeTruthy();
  });

  it('Vazgeç pencereyi kapatır, hiçbir şey yüklenmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls });
    const button = await screen.findByRole('button', { name: 'Fotoğraf yükle' });
    await waitFor(() => {
      expect(button.hasAttribute('disabled')).toBe(false);
    });
    await userEvent.upload(
      screen.getByLabelText('Defne Kaya için fotoğraf dosyası'),
      new File(['jpg'], 'defne.jpg', { type: 'image/jpeg' }),
    );
    const dialog = await findCropDialog('Fotoğrafı kırpın');
    await userEvent.click(within(dialog).getByRole('button', { name: 'Vazgeç' }));
    expect(screen.queryByRole('dialog', { name: 'Fotoğrafı kırpın' })).toBeNull();
    expect(calls[`PUT /api/v1/manage/staff/${defne}/photo If-Match`]).toBeUndefined();
  });

  it('kırpılan alan 400 pikselden küçükse büyütülmez, yüklenmez, pencerede neden yazar', async () => {
    const calls: Record<string, unknown[]> = {};
    fakeCropState.width = 1200;
    fakeCropState.height = 900;
    renderApp('/personel', { calls });
    try {
      const button = await screen.findByRole('button', { name: 'Fotoğraf yükle' });
      await waitFor(() => {
        expect(button.hasAttribute('disabled')).toBe(false);
      });
      await userEvent.upload(
        screen.getByLabelText('Defne Kaya için fotoğraf dosyası'),
        new File(['jpg'], 'defne.jpg', { type: 'image/jpeg' }),
      );
      const dialog = await findCropDialog('Fotoğrafı kırpın');
      // Klavyeyle yakınlaştır ve kaydır: 900 px kenar 400'ün altına iner.
      const stage = within(dialog).getByRole('application', { name: /Kırpma alanı/ });
      stage.focus();
      await userEvent.keyboard('++++++++++');
      await userEvent.keyboard('{ArrowLeft}{ArrowUp}');
      await userEvent.click(within(dialog).getByRole('button', { name: 'Kaydet' }));
      expect(within(dialog).getByRole('alert').textContent).toBe(
        'Fotoğraf en az 400 × 400 piksel olmalı.',
      );
      expect(calls[`PUT /api/v1/manage/staff/${defne}/photo If-Match`]).toBeUndefined();
      // Uzaklaştırınca hata kalkar; en uzakta kaydedilir.
      await userEvent.click(within(dialog).getByRole('button', { name: 'Uzaklaştır' }));
      expect(within(dialog).queryByRole('alert')).toBeNull();
      for (let i = 0; i < 12; i += 1) {
        const zoomOut = within(dialog).getByRole('button', { name: 'Uzaklaştır' });
        if (zoomOut.hasAttribute('disabled')) break;
        await userEvent.click(zoomOut);
      }
      await userEvent.click(within(dialog).getByRole('button', { name: 'Kaydet' }));
      expect(await screen.findByText('Fotoğraf kaydedildi')).toBeTruthy();
      expect(fakeCropImage.renderCrop.mock.lastCall?.[1].outputEdge).toBe(900);
    } finally {
      fakeCropState.width = 800;
      fakeCropState.height = 800;
    }
  });

  it('fotoğraf varken kartta Kaldır; onay sormadan sürümle siler, baş harfler döner', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls, staffPhoto: true });
    const cards = await screen.findByRole('list', { name: 'Personel' });
    const remove = await within(cards).findByRole('button', { name: 'Fotoğrafı kaldır' });
    expect(within(cards).getAllByRole('button', { name: 'Fotoğrafı kaldır' })).toHaveLength(1);
    await waitFor(() => {
      expect(remove.hasAttribute('disabled')).toBe(false);
    });
    await userEvent.click(remove);
    expect(await screen.findByText('Fotoğraf kaldırıldı')).toBeTruthy();
    expect(screen.queryByRole('dialog')).toBeNull();
    expect(calls[`DELETE /api/v1/manage/staff/${defne}/photo If-Match`]).toEqual(['7']);
    await waitFor(() => {
      expect(within(cards).queryByRole('button', { name: 'Fotoğrafı kaldır' })).toBeNull();
    });
  });

  it('fotoğraf yokken Kaldır görünmez', async () => {
    renderApp('/personel');
    await screen.findByRole('button', { name: 'Fotoğraf yükle' });
    expect(screen.queryByRole('button', { name: 'Fotoğrafı kaldır' })).toBeNull();
  });

  it('PNG/JPG olmayan veya 2 MB üstü dosya gönderilmez', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls });
    await screen.findByRole('button', { name: 'Fotoğraf yükle' });
    const input = screen.getByLabelText('Defne Kaya için fotoğraf dosyası');
    await userEvent.upload(input, new File(['gif'], 'a.gif', { type: 'image/gif' }), {
      applyAccept: false,
    });
    expect(await screen.findByText('Fotoğraf PNG veya JPG olmalı.')).toBeTruthy();
    await userEvent.upload(
      input,
      new File([new Uint8Array(2 * 1024 * 1024 + 1)], 'a.png', { type: 'image/png' }),
    );
    expect(await screen.findByText('Fotoğraf en fazla 2 MB olabilir.')).toBeTruthy();
    expect(calls[`PUT /api/v1/manage/staff/${defne}/photo If-Match`]).toBeUndefined();
  });

  it('sunucu küçük resmi reddederse nedenini yazar', async () => {
    renderApp('/personel', { saveError: 'validation_failed:photo' });
    const button = await screen.findByRole('button', { name: 'Fotoğraf yükle' });
    await waitFor(() => {
      expect(button.hasAttribute('disabled')).toBe(false);
    });
    await userEvent.upload(
      screen.getByLabelText('Defne Kaya için fotoğraf dosyası'),
      new File(['png'], 'a.png', { type: 'image/png' }),
    );
    await saveCrop('Fotoğrafı kırpın');
    expect(await screen.findByText('Fotoğraf en az 400 × 400 piksel olmalı.')).toBeTruthy();
  });
});

// Kural: #489 (salon-paneli/PersonelDuzenle), T-182: telefon değişince eski numara giriş yapamaz, yeni numaraya davet.
describe('personeli düzenle', () => {
  const openEdit = async (name: string) => {
    const cards = await screen.findByRole('list', { name: 'Personel' });
    await userEvent.click(within(cards).getByRole('button', { name: new RegExp(`^${name}`) }));
    await userEvent.click(await within(cards).findByRole('button', { name: 'Düzenle' }));
    return screen.findByRole('dialog', { name: 'Personeli düzenle' });
  };

  it('bilgiler sürümle kaydedilir; telefon değişince uyarı ve davet seçeneği', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls, withServices: true });
    const drawer = await openEdit('Mert Demir');
    expect(within(drawer).getByText(/Mert Demir · Personel · Davet kabul edildi/)).toBeTruthy();
    const phone = within(drawer).getByLabelText<HTMLInputElement>('Cep telefonu');
    expect(phone.value).toBe('0538 274 19 05');
    expect(within(drawer).queryByText('Telefon değişiyor')).toBeNull();

    await userEvent.clear(phone);
    await userEvent.type(phone, '0538 274 19 06');
    expect(within(drawer).getByText('Telefon değişiyor')).toBeTruthy();
    expect(within(drawer).getByText(/0538 274 19 05 artık giriş yapamaz/)).toBeTruthy();
    const title = within(drawer).getByLabelText('Unvan');
    await userEvent.type(title, 'Berber');
    const sale = within(drawer).getByLabelText<HTMLInputElement>('Paket satışı primi');
    await userEvent.clear(sale);
    await userEvent.type(sale, '12');
    await userEvent.click(within(drawer).getByRole('button', { name: 'Kaydet' }));

    expect(await screen.findByText('Mert Demir kaydedildi')).toBeTruthy();
    const staffPath = '/api/v1/manage/staff/0193a8f0-0000-7000-8000-0000000000c2';
    expect(calls[staffPath]).toEqual([
      {
        fullName: 'Mert Demir',
        title: 'Berber',
        calendarColor: '#0F6E5C',
        serviceCommissionPercent: 20,
        saleCommissionPercent: 12,
        isBookableOnline: true,
        role: 'Staff',
        phone: '+905382741906',
        sendInvite: true,
      },
    ]);
    expect(calls[`PATCH ${staffPath} If-Match`]).toBeTruthy();
  });

  it('numara başka üyelikteyse alanda hata', async () => {
    renderApp('/personel', { withServices: true, saveError: 'phone_already_exists' });
    const drawer = await openEdit('Mert Demir');
    const phone = within(drawer).getByLabelText('Cep telefonu');
    await userEvent.clear(phone);
    await userEvent.type(phone, '0532 418 77 05');
    await userEvent.click(within(drawer).getByRole('button', { name: 'Kaydet' }));
    expect(await within(drawer).findByText('Bu numara zaten kayıtlı.')).toBeTruthy();
  });

  it('pasifleştirme onayla yapılır', async () => {
    const calls: Record<string, unknown[]> = {};
    renderApp('/personel', { calls, withServices: true });
    const drawer = await openEdit('Mert Demir');
    await userEvent.click(within(drawer).getByRole('button', { name: 'Personeli pasifleştir' }));
    const confirm = await screen.findByRole('dialog', { name: 'Mert Demir pasifleştirilsin mi?' });
    await userEvent.click(within(confirm).getByRole('button', { name: 'Pasifleştir' }));
    expect(await screen.findByText('Mert Demir pasifleştirildi')).toBeTruthy();
    expect(calls['/api/v1/manage/staff/0193a8f0-0000-7000-8000-0000000000c2']).toEqual([
      { isActive: false },
    ]);
  });

  it('sahipte telefon kapalı, rol ve pasifleştirme yok', async () => {
    renderApp('/personel', { withServices: true });
    const drawer = await openEdit('Defne Kaya');
    expect(within(drawer).getByLabelText<HTMLInputElement>('Cep telefonu').disabled).toBe(true);
    expect(within(drawer).getByText('İşletme sahibinin numarası buradan değişmez')).toBeTruthy();
    expect(within(drawer).queryByLabelText('Rol')).toBeNull();
    expect(within(drawer).queryByRole('button', { name: 'Personeli pasifleştir' })).toBeNull();
  });
});

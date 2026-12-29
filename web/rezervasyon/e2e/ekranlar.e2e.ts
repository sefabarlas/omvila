import { expect, test } from '@playwright/test';
import type { Page } from '@playwright/test';
import { offerCode, reviewCode, reviewedFixture } from '../src/test/d5-fixtures';
import { bookingApi, offerApi, reviewApi } from './support';
import type { BookingOptions } from './support';

// Görsel karşılaştırma (test-stratejisi.md): akış ekranlarının açık ve koyu görüntüleri e2e-results/ekranlar altına
// yazılır; design/ekranlar/rezervasyon-sayfasi ile yan yana insan gözüyle karşılaştırılır (sonuç:
// docs/dilimler/dilim-02-tasarim-karsilastirma.md). Otomatik piksel karşılaştırması yok. Salon kartları e2e/api-stub.mjs,
// akış verisi test verisidir. Telefon 390 px, masaüstü 1280 px.
interface ScreenCase {
  name: string;
  desktop?: boolean;
  /** Salon bağlantı adı; varsayılan kuafor-defne (tek şube). */
  slug?: string;
  api?: BookingOptions;
  /** Salon sayfası yerine açılacak adres (SMS bağlantıları: /b/, /d/). */
  path?: string;
  /** Akış uçları yerine kurulacak test yanıtları (path ile). */
  setup?: (page: Page) => Promise<unknown>;
  /** Ekrana kadar akışı yürütür. */
  reach: (page: Page) => Promise<void>;
}

const next = (page: Page) => page.getByRole('button', { name: 'Devam et' }).click();

async function services(page: Page) {
  await page.getByText('Saç kesimi', { exact: true }).click();
  await page.getByText('Fön', { exact: true }).click();
}

async function time(page: Page) {
  await services(page);
  await next(page);
  await page.getByRole('radio', { name: /Defne Kaya/ }).click();
  await next(page);
  await page.getByRole('radio', { name: '14:30' }).click();
}

async function details(page: Page) {
  await time(page);
  await next(page);
  await page.getByLabel('Ad soyad').fill('Ayşe Yılmaz');
  await page.getByLabel('Telefon numaranız').fill('532 123 45 67');
  await page.getByText(/okudum ve anladım/).click();
}

async function code(page: Page) {
  await details(page);
  await page.getByRole('button', { name: 'Doğrulama kodu gönder' }).click();
  await page.getByRole('textbox', { name: 'Doğrulama kodu, hane 1' }).fill('4821');
}

async function confirm(page: Page) {
  await code(page);
  await page.getByRole('textbox', { name: 'Doğrulama kodu, hane 5' }).fill('93');
  await expect(page.getByRole('button', { name: 'Randevuyu oluştur' })).toBeVisible();
}

const screens: ScreenCase[] = [
  {
    name: 'Sube',
    slug: 'kuafor-defne-subeler',
    reach: (page) =>
      expect(page.getByRole('heading', { name: 'Hangi şubeye gelmek istersiniz?' })).toBeVisible(),
  },
  { name: 'Main', reach: services },
  {
    name: 'Personel',
    reach: async (page) => {
      await services(page);
      await next(page);
      await page.getByRole('radio', { name: /Defne Kaya/ }).click();
    },
  },
  { name: 'Saat', reach: time },
  {
    name: 'DoluGun',
    reach: async (page) => {
      await time(page);
      await page.getByRole('radio', { name: '26 Kasım Perşembe, boş saat yok' }).click();
      await expect(page.getByRole('heading', { name: 'Perşembe dolu' })).toBeVisible();
    },
  },
  { name: 'Telefon', reach: details },
  {
    name: 'Aydinlatma',
    path: '/kuafor-defne/aydinlatma',
    setup: () => Promise.resolve(),
    reach: (page) =>
      expect(page.getByRole('heading', { level: 1, name: 'Aydınlatma metni' })).toBeVisible(),
  },
  { name: 'Kod', reach: code },
  { name: 'Onay', reach: confirm },
  {
    name: 'Basari',
    reach: async (page) => {
      await confirm(page);
      await page.getByRole('button', { name: 'Randevuyu oluştur' }).click();
      await expect(page.getByRole('heading', { name: 'Randevunuz onaylandı' })).toBeVisible();
    },
  },
  {
    name: 'Talep',
    api: { requiresApproval: true },
    reach: async (page) => {
      await confirm(page);
      await page.getByRole('button', { name: 'Randevuyu oluştur' }).click();
      await expect(page.getByRole('heading', { name: 'Talebiniz alındı' })).toBeVisible();
    },
  },
  // Dilim 4: Onay.png kapora kutusu, Havale.png, havale bildirildikten sonra "İşletme onayı bekleniyor".
  { name: 'OnayKapora', api: { deposit: true }, reach: confirm },
  {
    name: 'Havale',
    api: { deposit: true },
    reach: async (page) => {
      await confirm(page);
      await page.getByRole('button', { name: 'Randevuyu oluştur' }).click();
      await expect(
        page.getByRole('heading', { name: 'Kaporayı havale ile gönderin' }),
      ).toBeVisible();
    },
  },
  {
    name: 'HavaleBildirildi',
    api: { deposit: true },
    reach: async (page) => {
      await confirm(page);
      await page.getByRole('button', { name: 'Randevuyu oluştur' }).click();
      await page.getByRole('button', { name: 'Havaleyi yaptım, işletmeye bildir' }).click();
      await expect(page.getByRole('heading', { name: 'İşletme onayı bekleniyor' })).toBeVisible();
    },
  },
  { name: 'Masaustu', desktop: true, reach: services },
  { name: 'MasaustuSaat', desktop: true, reach: time },
  { name: 'MasaustuOnay', desktop: true, reach: confirm },
  // Durumlar.png: saat az önce doldu, SMS kodu deneme sınırı, online randevu kapalı, bağlantı yok (aşağıda). Kapora
  // gelmedi ve bağlantı geçersiz randevum.e2e.ts'te.
  {
    name: 'DurumSaatDoldu',
    api: { slotTaken: true },
    reach: async (page) => {
      await confirm(page);
      await page.getByRole('button', { name: 'Randevuyu oluştur' }).click();
      await expect(page.getByText('14:30 artık boş değil.')).toBeVisible();
    },
  },
  {
    name: 'DurumKodSiniri',
    api: { otpLimited: true },
    reach: async (page) => {
      await details(page);
      await page.getByRole('button', { name: 'Doğrulama kodu gönder' }).click();
      await expect(page.getByText('Çok fazla deneme yaptınız.')).toBeVisible();
    },
  },
  // Dilim 5: DoluGun bekleme listesi formu (yukarıda), katılım sonucu, Onay paket kutusu, BeklemeTeklif, BeklemeDoldu,
  // değerlendirme (/d/; web tasarımı yok, musteri-uygulamasi/Degerlendir ile karşılaştırılır).
  {
    name: 'BeklemeKatildi',
    reach: async (page) => {
      await time(page);
      await page.getByRole('radio', { name: '26 Kasım Perşembe, boş saat yok' }).click();
      await page.getByRole('button', { name: 'Öğleden sonra' }).click();
      await page.getByRole('button', { name: 'Akşam' }).click();
      await page.getByRole('button', { name: 'Bekleme listesine katıl' }).click();
      await page.getByLabel('Ad soyad').fill('Ayşe Yılmaz');
      await page.getByLabel('Telefon numaranız').fill('532 123 45 67');
      await page.getByText(/okudum ve anladım/).click();
      await page.getByRole('button', { name: 'Doğrulama kodu gönder' }).click();
      await page.getByRole('textbox', { name: 'Doğrulama kodu, hane 1' }).fill('482193');
      await expect(
        page.getByRole('heading', { name: 'Bekleme listesine katıldınız' }),
      ).toBeVisible();
    },
  },
  {
    name: 'OnayPaket',
    api: { deposit: true, packages: true },
    reach: async (page) => {
      await confirm(page);
      await expect(page.getByRole('switch', { name: 'Fön paketinizden düşülsün' })).toBeChecked();
    },
  },
  {
    name: 'BeklemeTeklif',
    path: `/b/${offerCode}`,
    setup: (page) => offerApi(page),
    reach: (page) =>
      expect(page.getByRole('heading', { name: 'Merve, beklediğiniz saat boşaldı' })).toBeVisible(),
  },
  {
    name: 'BeklemeDoldu',
    path: `/b/${offerCode}`,
    setup: (page) => offerApi(page, { status: 'Expired' }),
    reach: (page) =>
      expect(page.getByRole('heading', { name: 'Bu saatin süresi doldu' })).toBeVisible(),
  },
  {
    name: 'Degerlendir',
    path: `/d/${reviewCode}`,
    setup: (page) => reviewApi(page),
    reach: async (page) => {
      await expect(page.getByRole('heading', { name: "Kuaför Defne'de nasıldı?" })).toBeVisible();
      await page.getByRole('radio', { name: '4 yıldız, Çok iyi' }).check({ force: true });
    },
  },
  {
    name: 'DegerlendirZaten',
    path: `/d/${reviewCode}`,
    setup: (page) => reviewApi(page, reviewedFixture()),
    reach: (page) =>
      expect(
        page.getByRole('heading', { name: 'Bu randevuyu zaten değerlendirdiniz' }),
      ).toBeVisible(),
  },
  {
    name: 'DurumOnlineKapali',
    slug: 'kuafor-defne-kapali',
    reach: (page) => expect(page.getByRole('link', { name: 'İşletmeyi ara' })).toBeVisible(),
  },
  // Durumlar.png "Bağlantı yok": personel seçildikten sonra tarayıcı çevrimdışı; Saat adımının istekleri düşer ve
  // çevrimdışı deseni (LoadError: bilgi tonu, "İnternet bağlantısı yok.") görünür.
  {
    name: 'DurumBaglantiYok',
    reach: async (page) => {
      await goOfflineOnTimeStep(page);
    },
  },
];

async function goOfflineOnTimeStep(page: Page) {
  await services(page);
  await next(page);
  await page.getByRole('radio', { name: /Defne Kaya/ }).click();
  // Test yanıtları (page.route) çevrimdışını aşar; API istekleri ayrıca bağlantı yok hatasıyla düşürülür.
  await page.context().setOffline(true);
  await page.route('http://localhost:4011/**', (route) => route.abort('internetdisconnected'));
  await next(page);
  await expect(page.getByText('İnternet bağlantısı yok.')).toBeVisible();
}

test('bağlantı gelince Saat adımı kendiliğinden yeniden yüklenir (Durumlar.png § Bağlantı yok)', async ({
  page,
}) => {
  await bookingApi(page);
  await page.goto('/kuafor-defne');
  await goOfflineOnTimeStep(page);
  await page.unroute('http://localhost:4011/**');
  await page.context().setOffline(false);
  await expect(page.getByRole('radio', { name: '14:30' })).toBeVisible();
  await expect(page.getByText('İnternet bağlantısı yok.')).toBeHidden();
});

for (const theme of ['light', 'dark'] as const) {
  for (const screen of screens) {
    test(`${screen.name} (${theme === 'light' ? 'açık' : 'koyu'})`, async ({ page }) => {
      const errors: string[] = [];
      page.on('pageerror', (error) => errors.push(error.message));
      if (screen.desktop) await page.setViewportSize({ width: 1280, height: 1000 });
      await page.emulateMedia({ colorScheme: theme });
      if (screen.setup) await screen.setup(page);
      else await bookingApi(page, screen.api);
      await page.goto(screen.path ?? `/${screen.slug ?? 'kuafor-defne'}`);
      if (!screen.path) {
        await expect(page.getByRole('heading', { level: 1, name: 'Kuaför Defne' })).toBeAttached();
      }
      await screen.reach(page);
      await page.screenshot({
        path: `e2e-results/ekranlar/${screen.name}${theme === 'dark' ? 'Koyu' : ''}.png`,
        fullPage: true,
        animations: 'disabled',
      });
      expect(errors).toEqual([]);
    });
  }
}

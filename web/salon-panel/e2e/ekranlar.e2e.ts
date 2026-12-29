import { expect, test } from '@playwright/test';
import type { Page } from '@playwright/test';
import {
  ownerOnlyStaffDemo,
  ownerSession,
  ownerSessionPatch,
  rolesDemo,
  timeOffDemo,
  twoBranchSession,
} from './access-demo';
import { calendarDemo, demoNow, demoSunday, overviewDemo } from './calendar-demo';
import { cashDemo, checkoutDemo } from './cash-demo';
import { giftVoucherRoutes, giftVouchersDemo } from './gift-vouchers-demo';
import { loyaltyDemo } from './loyalty-demo';
import { customersDemo, demoCustomerId } from './customers-demo';
import { newAppointmentDemo } from './new-appointment-demo';
import { packagesDemo } from './packages-demo';
import { productRoutes, productsDemo } from './products-demo';
import { queuesDemo } from './queues-demo';
import { myCommissionDemo, reportsDemo } from './reports-demo';
import { reviewsDemo } from './reviews-demo';
import { serviceInUseDemo, servicesDemo, staffServicesDemo } from './services-demo';
import { emptyDayDemo, firstWeekDemo, loginDemo, onboardingDemo } from './setup-demo';
import { subscriptionDemo, subscriptionSession } from './subscription-demo';
import { depositSetup, fullPageShot, sessionAs, signedOut } from './support';

// Görsel karşılaştırma (test-stratejisi.md): ekranların açık ve koyu ekran görüntüleri e2e-results/ekranlar altına
// yazılır; tasarım görüntüleriyle (design/ekranlar/salon-paneli) yan yana insan gözüyle karşılaştırılır. Otomatik piksel
// karşılaştırması yok (Prism örnek verisi tasarımdaki verilerden farklı). Takvim ekranları tasarımdaki veriyle
// (calendar-demo.ts), müşteri ekranları customers-demo.ts ile açılır.
interface ScreenCase {
  path: string;
  name: string;
  heading: string | RegExp;
  setup?: (page: Page) => Promise<void>;
  /** Ekran görüntüsünden önce (yan paneli açmak gibi). */
  act?: (page: Page) => Promise<void>;
  /** Tablet kırılımları (web/salon-panel/AGENTS.md: 1199 → ikon şeridi, 899 → tek sütun); varsayılan 1440×900. */
  viewport?: { width: number; height: number };
}

const dayCalendar = (page: Page) =>
  expect(page.getByRole('region', { name: 'Günlük takvim' })).toBeVisible();
const packageScreen = (page: Page) =>
  expect(
    page.getByRole('region', { name: 'Süresi yaklaşanlar' }).getByText('Melis Tunç'),
  ).toBeVisible();
const kvkkScreen = async (page: Page) => {
  await expect(page.getByText('OMVILA standart aydınlatma metni')).toBeVisible();
  await expect(page.getByRole('table', { name: 'Silme talepleri' })).toBeVisible();
};
const planSelectScreen = async (page: Page) => {
  await page.getByRole('button', { name: 'Plan seç' }).click();
  const dialog = page.getByRole('dialog', { name: 'Plan seç' });
  await dialog.getByRole('radio', { name: 'Salon', exact: true }).check();
  await expect(dialog.getByText('Ödenecek tutar (KDV dahil)')).toBeVisible();
  await settle(page);
};
const rolesScreen = async (page: Page) => {
  await expect(
    page.getByRole('table', { name: 'Kullanıcılar' }).getByText('Deniz Kara'),
  ).toBeVisible();
  await expect(page.getByRole('table', { name: 'Rol izinleri' })).toBeVisible();
  // "Personele ek yetkiler" (B5; rolesDemo): iptal kapalı, kapora açık (tasarımdaki gibi).
  await expect(page.getByRole('switch', { name: /Personel kapora işaretleyebilir/ })).toBeChecked();
};
const customerTable = (page: Page) =>
  expect(page.getByRole('table', { name: 'Müşteriler' })).toBeVisible();

/** Tam yetkili sahip oturumu ve sabit saat: menü ve ayar alt menüsü tasarımdaki gibi tam (Prism oturum örneği dar). */
const ownerScreen = async (page: Page) => {
  await page.clock.setFixedTime(demoNow);
  await ownerSession(page);
};
const ownerBothChannels = async (page: Page) => {
  await page.clock.setFixedTime(demoNow);
  await sessionAs(page, {
    ...ownerSessionPatch,
    messageChannels: { whatsAppEnabled: true, smsEnabled: true },
  });
};
const ownerDeposit = (depositAvailable?: boolean) => async (page: Page) => {
  await page.clock.setFixedTime(demoNow);
  await depositSetup(page, depositAvailable, ownerSessionPatch);
};
/**
 * İşletme bilgileri ve galeri (AyarlarIsletme 6 fotoğraf, GaleriKirp boş; T-165). Fotoğraflar tarayıcıda sayfanın
 * tokenlarıyla çizilen soyut görsellerdir (gerçek kişi fotoğrafı yok).
 */
const ownerGallery = (count: number) => async (page: Page) => {
  await ownerScreen(page);
  await page.route('http://localhost:4010/api/v1/manage/brand', async (route) => {
    if (route.request().method() !== 'GET') {
      await route.fallback();
      return;
    }

    const response = await route.fetch();
    const brand = (await response.json()) as Record<string, unknown>;
    const urls = await page.evaluate((total) => {
      const token = (name: string) =>
        getComputedStyle(document.documentElement).getPropertyValue(name).trim();
      const palettes = [
        ['--blok-kum', '--zemin-marka', '--blok-vurgu'],
        ['--zemin-marka', '--marka', '--blok-kum'],
        ['--zemin-vurgu-yumusak', '--blok-vurgu', '--zemin-marka'],
        ['--zemin-marka-yumusak', '--marka', '--vurgu'],
        ['--blok-vurgu', '--blok-kum', '--zemin-marka'],
        ['--blok-marka', '--zemin-marka-yumusak', '--vurgu'],
      ];
      return Array.from({ length: total }, (_, index) => {
        const [back = '', first = '', second = ''] = palettes[index % palettes.length] ?? [];
        const canvas = document.createElement('canvas');
        canvas.width = 400;
        canvas.height = 300;
        const context = canvas.getContext('2d');
        if (!context) throw new Error('canvas');
        context.fillStyle = token(back);
        context.fillRect(0, 0, 400, 300);
        context.fillStyle = token(first);
        context.beginPath();
        context.arc(130 + index * 20, 150, 90, 0, Math.PI * 2);
        context.fill();
        context.fillStyle = token(second);
        context.fillRect(230, 70 + index * 10, 110, 150);
        return canvas.toDataURL('image/jpeg');
      });
    }, count);
    const gallery = urls.map((url, index) => ({
      id: `0193a8f0-0000-7000-8000-0000000009${String(index).padStart(2, '0')}`,
      url,
    }));
    await route.fulfill({ response, json: { ...brand, gallery } });
  });
};
const ownerStaff = async (page: Page) => {
  await page.clock.setFixedTime(demoNow);
  await staffServicesDemo(page);
};

/** Marka askıda (dilim-13): sahip notu görür, personel görmez. */
const suspendedScreen = (role: 'Owner' | 'Staff') => async (page: Page) => {
  await page.clock.setFixedTime(demoNow);
  await sessionAs(page, (session) => ({
    user: {
      ...(session.user as object),
      fullName: role === 'Owner' ? 'Alya Kaya' : 'Zeynep Aksoy',
    },
    brand: { ...(session.brand as object), name: 'Kuaför Alya', status: 'Suspended' },
    membership: { role, branchIds: [], staffId: null },
    suspension: {
      suspendedUtc: '2026-11-20T11:10:00Z',
      ...(role === 'Owner'
        ? {
            messageToBrand:
              'Kaporası alınan randevuların verilmediğine dair şikâyetler aldık. Görüşmek için bize yazın.',
          }
        : {}),
    },
  }));
};

const screens: ScreenCase[] = [
  {
    path: '/',
    name: 'HesapAskida',
    heading: 'Hesabınız askıda',
    setup: suspendedScreen('Owner'),
  },
  {
    path: '/',
    name: 'HesapAskida375',
    heading: 'Hesabınız askıda',
    setup: suspendedScreen('Owner'),
    viewport: { width: 375, height: 812 },
  },
  {
    path: '/takvim',
    name: 'HesapAskidaPersonel',
    heading: 'İşletme hesabı askıda',
    setup: suspendedScreen('Staff'),
  },
  // T-130: kayıt formu "Adınız soyadınız" alanıyla; tasarımdaki değerlerle (Kayit, KayitKoyu).
  {
    path: '/kayit',
    name: 'Kayit',
    heading: 'İşletmenizi oluşturun',
    setup: signedOut,
    act: async (page) => {
      await page.getByLabel('Adınız soyadınız').fill('Alya Kaya');
      await page.getByLabel('İşletme adı').fill('Kuaför Alya');
      await page.getByLabel('Ne tür bir işletme?').selectOption('hair_salon');
      await page.getByLabel('Cep telefonunuz').fill('0532 418 77 05');
      await page
        .getByRole('checkbox', { name: 'Kullanım koşullarını okudum, kabul ediyorum' })
        .check();
      await page.getByRole('heading', { level: 1, name: 'İşletmenizi oluşturun' }).click();
    },
  },
  {
    path: '/',
    name: 'GenelBakis',
    heading: 'İyi günler, Defne',
    setup: overviewDemo,
    act: async (page) => {
      await expect(page.getByText('2 online talep onay bekliyor')).toBeVisible();
      await expect(page.getByText('Gizem Arslan kapora bekliyor')).toBeVisible();
      await expect(page.getByText('6 müşterinin tekrar zamanı geldi')).toBeVisible();
      await expect(
        page.getByRole('region', { name: 'Bu hafta doluluk' }).getByText('Zeynep Aksoy'),
      ).toBeVisible();
    },
  },
  {
    path: '/hizmetler',
    name: 'Hizmetler',
    heading: 'Hizmetler',
    setup: servicesDemo,
    act: (page) =>
      expect(page.getByRole('button', { name: 'Gelin saçı Prova dahil' })).toBeVisible(),
  },
  // Personel tasarımı dört kişilik dolu hâl (staffServicesDemo); tek kişilik hâl PersonelBos'tur.
  { path: '/personel', name: 'Personel', heading: 'Personel', setup: ownerStaff },
  {
    path: '/personel',
    name: 'Personel1199',
    heading: 'Personel',
    setup: ownerStaff,
    viewport: { width: 1199, height: 900 },
  },
  { path: '/profil', name: 'Profilim', heading: 'Profilim', setup: ownerScreen },
  {
    path: '/personel',
    name: 'FotografKirp',
    heading: 'Personel',
    setup: ownerStaff,
    act: (page) => pickTestImage(page, 'photo'),
  },
  {
    path: '/ayarlar/isletme',
    name: 'LogoKirp',
    heading: 'Ayarlar',
    setup: ownerScreen,
    act: (page) => pickTestImage(page, 'logo'),
  },
  {
    path: '/ayarlar/isletme',
    name: 'AyarlarIsletme',
    heading: 'Ayarlar',
    setup: ownerGallery(6),
    act: (page) => expect(page.getByRole('img', { name: 'Galeri fotoğrafı 6 / 6' })).toBeVisible(),
  },
  {
    path: '/ayarlar/isletme',
    name: 'GaleriKirp',
    heading: 'Ayarlar',
    setup: ownerGallery(0),
    act: (page) => pickTestImage(page, 'gallery'),
  },
  { path: '/ayarlar/sube', name: 'AyarlarSube', heading: 'Ayarlar', setup: ownerScreen },
  {
    path: '/ayarlar/randevu-kurallari',
    name: 'Ayarlar',
    heading: 'Ayarlar',
    setup: ownerDeposit(true),
    act: (page) => expect(page.getByText(/^Kapora IBAN’ı tanımlı · /)).toBeVisible(),
  },
  {
    path: '/ayarlar/randevu-kurallari',
    name: 'AyarlarKaporaYok',
    heading: 'Ayarlar',
    setup: ownerDeposit(false),
    act: (page) => expect(page.getByRole('button', { name: 'IBAN ekle' })).toBeVisible(),
  },
  {
    path: '/ayarlar/kapora',
    name: 'AyarlarOdeme',
    heading: 'Ayarlar',
    setup: ownerDeposit(),
    act: (page) => expect(page.getByText('OMVILA ödeme almaz.')).toBeVisible(),
  },
  {
    path: '/ayarlar/kapora',
    name: 'AyarlarOdeme1199',
    heading: 'Ayarlar',
    setup: ownerDeposit(),
    act: (page) => expect(page.getByText('OMVILA ödeme almaz.')).toBeVisible(),
    viewport: { width: 1199, height: 900 },
  },
  {
    path: '/ayarlar/kapora',
    name: 'AyarlarOdeme899',
    heading: 'Ayarlar',
    setup: ownerDeposit(),
    act: (page) => expect(page.getByText('OMVILA ödeme almaz.')).toBeVisible(),
    viewport: { width: 899, height: 1200 },
  },
  {
    path: '/ayarlar/sadakat',
    name: 'AyarlarSadakat',
    heading: 'Ayarlar',
    setup: ownerScreen,
    act: (page) => expect(page.getByRole('region', { name: 'Müşteri nasıl görür' })).toBeVisible(),
  },
  {
    path: '/ayarlar/sadakat',
    name: 'AyarlarSadakat899',
    heading: 'Ayarlar',
    setup: ownerScreen,
    act: (page) => expect(page.getByRole('region', { name: 'Müşteri nasıl görür' })).toBeVisible(),
    viewport: { width: 899, height: 1200 },
  },
  {
    path: '/ayarlar/rezervasyon',
    name: 'AyarlarRezervasyon',
    heading: 'Ayarlar',
    setup: ownerScreen,
  },
  {
    path: '/ayarlar/bildirimler',
    name: 'AyarlarBildirim',
    heading: 'Ayarlar',
    // WhatsApp ve SMS açık (canlıdaki durum): "Müşteri mesajlarını WhatsApp ile gönder" anahtarı görünür (H-07 K3).
    setup: ownerBothChannels,
    act: (page) => expect(page.getByRole('heading', { name: 'SMS şablonları' })).toBeVisible(),
  },
  {
    path: '/ayarlar/bildirimler',
    name: 'AyarlarBildirim899',
    heading: 'Ayarlar',
    // WhatsApp ve SMS açık (canlıdaki durum): "Müşteri mesajlarını WhatsApp ile gönder" anahtarı görünür (H-07 K3).
    setup: ownerBothChannels,
    act: (page) => expect(page.getByRole('heading', { name: 'SMS şablonları' })).toBeVisible(),
    viewport: { width: 899, height: 1200 },
  },
  {
    path: '/takvim',
    name: 'Main',
    heading: 'Takvim',
    setup: calendarDemo,
    act: dayCalendar,
  },
  // Tablet tasarımları 1024×768 ve 768×1024; kırılım sınırları (1199, 899) ayrıca denenir.
  {
    path: '/takvim',
    name: 'TabletTakvim',
    heading: 'Takvim',
    setup: calendarDemo,
    act: dayCalendar,
    viewport: { width: 1024, height: 768 },
  },
  {
    path: '/takvim',
    name: 'TabletTakvim1199',
    heading: 'Takvim',
    setup: calendarDemo,
    act: dayCalendar,
    viewport: { width: 1199, height: 900 },
  },
  {
    path: '/takvim',
    name: 'TabletDikeyTakvim',
    heading: 'Takvim',
    setup: calendarDemo,
    act: dayCalendar,
    viewport: { width: 768, height: 1024 },
  },
  {
    path: '/takvim',
    name: 'TabletDikeyTakvim899',
    heading: 'Takvim',
    setup: calendarDemo,
    act: dayCalendar,
    viewport: { width: 899, height: 1100 },
  },
  {
    path: '/takvim?gorunum=hafta',
    name: 'HaftaTakvim',
    heading: 'Takvim',
    setup: calendarDemo,
    act: (page) =>
      expect(page.getByRole('region', { name: 'Defne Kaya haftalık takvim' })).toBeVisible(),
  },
  {
    path: `/takvim?tarih=${demoSunday}`,
    name: 'TakvimKapali',
    heading: 'Takvim',
    setup: calendarDemo,
    act: (page) => expect(page.getByRole('heading', { name: 'Kapalı gün' })).toBeVisible(),
  },
  {
    path: '/takvim',
    name: 'RandevuOnayli',
    heading: 'Takvim',
    setup: calendarDemo,
    act: async (page) => {
      await page.getByRole('button', { name: /^Derya Şahin/ }).click();
      await expect(
        page
          .getByRole('dialog', { name: 'Randevu · #A-20476 · Telefonla' })
          .getByText('13:00–13:45'),
      ).toBeVisible();
      // Yan panelin açılış hareketi bitsin.
      await page.waitForFunction(() =>
        document.getAnimations().every((animation) => animation.playState !== 'running'),
      );
    },
  },
  {
    path: '/takvim',
    name: 'YeniRandevu',
    heading: 'Takvim',
    setup: newAppointmentDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Randevu ekle', exact: true }).click();
      const dialog = page.getByRole('dialog', { name: 'Yeni randevu' });
      await dialog.getByRole('searchbox', { name: 'Müşteri ara' }).fill('Derya');
      await dialog.getByRole('button', { name: /Derya Şahin · 0532 760 21 18/ }).click();
      await dialog.getByRole('button', { name: 'Saç kesimi · 45 dk' }).click();
      await dialog.getByRole('radio', { name: '14:30' }).check();
      await expect(dialog.getByText('Çar 25 Kas · 14:30–15:15')).toBeVisible();
      // Anahtarın kutusu görünmez (Switch); etikete tıklanır.
      await dialog
        .locator('label', { has: page.getByRole('switch', { name: /Kapora iste/ }) })
        .click();
      await expect(dialog.getByLabel('Kapora tutarı (₺)')).toHaveValue('150');
      await page.waitForFunction(() =>
        document.getAnimations().every((animation) => animation.playState !== 'running'),
      );
    },
  },
  {
    path: '/takvim',
    name: 'OdemeAl',
    heading: 'Takvim',
    setup: checkoutDemo,
    act: async (page) => {
      await page.getByRole('button', { name: /^Selin Öztürk/ }).click();
      await page.getByRole('button', { name: 'Tamamla ve ödeme al' }).click();
      const dialog = page.getByRole('dialog', { name: 'Tamamla ve ödeme al' });
      await dialog.getByText('Kart', { exact: true }).click();
      await expect(dialog.getByText('Kapora (havale, 11 Kas)')).toBeVisible();
      await page.waitForFunction(() =>
        document.getAnimations().every((animation) => animation.playState !== 'running'),
      );
    },
  },
  {
    path: '/takvim',
    name: 'OdemeAlHediye',
    heading: 'Takvim',
    setup: async (page) => {
      await checkoutDemo(page);
      await loyaltyDemo(page);
    },
    act: async (page) => {
      await page.getByRole('button', { name: /^Selin Öztürk/ }).click();
      await page.getByRole('button', { name: 'Tamamla ve ödeme al' }).click();
      const dialog = page.getByRole('dialog', { name: 'Tamamla ve ödeme al' });
      await dialog
        .locator('label', { has: page.getByRole('switch', { name: /Sadakat hediyesini kullan/ }) })
        .click();
      await dialog.getByText('Kart', { exact: true }).click();
      await expect(dialog.getByText('Hediye', { exact: true })).toBeVisible();
      await page.waitForFunction(() =>
        document.getAnimations().every((animation) => animation.playState !== 'running'),
      );
    },
  },
  {
    path: '/kasa',
    name: 'Kasa',
    heading: 'Kasa',
    setup: cashDemo,
    act: async (page) => {
      await expect(page.getByRole('table', { name: 'Günün tahsilatları' })).toBeVisible();
      await page.getByLabel('Sayılan nakit').fill('3.400');
    },
  },
  // Dilim 9 (C4 hediye çeki): HediyeCekleri, HediyeCekleriBos, HediyeCekiSat, HediyeCekiOlustu, HediyeCekiDetay,
  // OdemeAlHediyeCeki, KasaHediyeCeki; tablet kırılımları liste ekranında.
  {
    path: '/kasa/hediye-cekleri',
    name: 'HediyeCekleri',
    heading: 'Hediye çekleri',
    setup: giftVouchersDemo,
    act: (page) =>
      expect(
        page.getByRole('table', { name: 'Hediye çekleri' }).getByText('7K4M-Q2PX'),
      ).toBeVisible(),
  },
  {
    path: '/kasa/hediye-cekleri',
    name: 'HediyeCekleri1199',
    heading: 'Hediye çekleri',
    setup: giftVouchersDemo,
    act: (page) =>
      expect(
        page.getByRole('table', { name: 'Hediye çekleri' }).getByText('7K4M-Q2PX'),
      ).toBeVisible(),
    viewport: { width: 1199, height: 900 },
  },
  {
    path: '/kasa/hediye-cekleri',
    name: 'HediyeCekleri899',
    heading: 'Hediye çekleri',
    setup: giftVouchersDemo,
    act: (page) =>
      expect(
        page.getByRole('table', { name: 'Hediye çekleri' }).getByText('7K4M-Q2PX'),
      ).toBeVisible(),
    viewport: { width: 899, height: 1200 },
  },
  {
    path: '/kasa/hediye-cekleri',
    name: 'HediyeCekleriBos',
    heading: 'Hediye çekleri',
    setup: (page) => giftVouchersDemo(page, { empty: true }),
    act: (page) =>
      expect(page.getByRole('button', { name: 'Hediye çeki sat' }).first()).toBeVisible(),
  },
  {
    path: '/kasa/hediye-cekleri',
    name: 'HediyeCekiSat',
    heading: 'Hediye çekleri',
    setup: giftVouchersDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Hediye çeki sat' }).first().click();
      const dialog = page.getByRole('dialog', { name: 'Hediye çeki sat' });
      await expect(dialog.getByLabel('Tutar')).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/kasa/hediye-cekleri',
    name: 'HediyeCekiOlustu',
    heading: 'Hediye çekleri',
    setup: giftVouchersDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Hediye çeki sat' }).first().click();
      const dialog = page.getByRole('dialog', { name: 'Hediye çeki sat' });
      await dialog.getByRole('button', { name: /al ve çeki oluştur$/ }).click();
      await expect(page.getByRole('dialog', { name: 'Hediye çeki hazır' })).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/kasa/hediye-cekleri',
    name: 'HediyeCekiDetay',
    heading: 'Hediye çekleri',
    setup: giftVouchersDemo,
    act: async (page) => {
      await page.getByRole('table', { name: 'Hediye çekleri' }).getByText('H4QA-9VJX').click();
      await expect(page.getByRole('dialog').getByText('Derya Şahin')).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/takvim',
    name: 'OdemeAlHediyeCeki',
    heading: 'Takvim',
    setup: async (page) => {
      await checkoutDemo(page);
      await giftVoucherRoutes(page);
    },
    act: async (page) => {
      await page.getByRole('button', { name: /^Selin Öztürk/ }).click();
      await page.getByRole('button', { name: 'Tamamla ve ödeme al' }).click();
      const dialog = page.getByRole('dialog', { name: 'Tamamla ve ödeme al' });
      await dialog.getByText('Hediye çeki', { exact: true }).click();
      await dialog.getByLabel('Çek kodu').fill('R8TD-3HWN');
      await expect(dialog.getByText(/ödemeden sonra/)).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/kasa',
    name: 'KasaHediyeCeki',
    heading: 'Kasa',
    setup: (page) => cashDemo(page, { giftVouchers: true }),
    act: (page) =>
      expect(
        page
          .getByRole('table', { name: 'Günün tahsilatları' })
          .getByText('Hediye çeki satışı · 7K4M-Q2PX'),
      ).toBeVisible(),
  },
  // Dilim 11 (C3 ürün satışı ve stok): Urunler, UrunlerBos, UrunEkle, UrunDetay, StokHareketi, StokSayimi, UrunSat,
  // OdemeAlUrun, KasaUrun, UrunIade.
  {
    path: '/kasa/urunler',
    name: 'Urunler',
    heading: 'Ürünler',
    setup: productsDemo,
    act: (page) =>
      expect(
        page.getByRole('table', { name: 'Ürünler' }).getByText('Nem maskesi 200 ml'),
      ).toBeVisible(),
  },
  {
    path: '/kasa/urunler',
    name: 'UrunlerBos',
    heading: 'Ürünler',
    setup: (page) => productsDemo(page, { empty: true }),
    act: (page) => expect(page.getByText('Henüz ürün yok')).toBeVisible(),
  },
  {
    path: '/kasa/urunler',
    name: 'UrunEkle',
    heading: 'Ürünler',
    setup: productsDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Ürün ekle' }).click();
      const dialog = page.getByRole('dialog', { name: 'Ürün ekle' });
      await dialog.getByLabel('Ürün adı').fill('Onarıcı saç kremi 250 ml');
      await dialog.getByLabel('Ürün markası (isteğe bağlı)').fill('Saflora');
      await dialog.getByLabel('Satış fiyatı').fill('440');
      await settle(page);
    },
  },
  {
    path: '/kasa/urunler',
    name: 'UrunDetay',
    heading: 'Ürünler',
    setup: productsDemo,
    act: async (page) => {
      await page.getByRole('table', { name: 'Ürünler' }).getByText('Nem maskesi 200 ml').click();
      await expect(
        page.getByRole('dialog').getByText('Tedarikçi teslimatı', { exact: false }),
      ).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/kasa/urunler',
    name: 'StokHareketi',
    heading: 'Ürünler',
    setup: productsDemo,
    act: async (page) => {
      await page.getByRole('table', { name: 'Ürünler' }).getByText('Nem maskesi 200 ml').click();
      await page.getByRole('dialog').getByRole('button', { name: 'Stok girişi' }).click();
      const dialog = page.getByRole('dialog', { name: 'Stok hareketi' });
      await dialog.getByLabel('Adet').fill('12');
      await dialog.getByLabel('Not (isteğe bağlı)').fill('Tedarikçi teslimatı');
      await settle(page);
    },
  },
  {
    path: '/kasa/urunler/sayim',
    name: 'StokSayimi',
    heading: 'Stok sayımı',
    setup: productsDemo,
    act: async (page) => {
      await page.getByLabel('Onarıcı şampuan 250 ml sayılan adet').fill('15');
      await page.getByLabel('Nem maskesi 200 ml sayılan adet').fill('1');
      await page.getByLabel('Mor şampuan 300 ml sayılan adet').fill('4');
      await expect(page.getByRole('button', { name: 'Sayımı kaydet' })).toBeEnabled();
      await page.getByLabel('Mor şampuan 300 ml sayılan adet').blur();
      await settle(page);
    },
  },
  {
    path: '/kasa/urunler',
    name: 'UrunSat',
    heading: 'Ürünler',
    setup: productsDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Ürün sat' }).click();
      const dialog = page.getByRole('dialog', { name: 'Ürün sat' });
      const search = dialog.getByLabel('Ürün adı veya barkodla ekle');
      await search.fill('Onarıcı');
      await dialog.getByRole('button', { name: /^Onarıcı şampuan 250 ml/ }).click();
      await dialog.getByRole('button', { name: 'Onarıcı şampuan 250 ml adedini artır' }).click();
      await search.fill('Argan');
      await dialog.getByRole('button', { name: /^Argan bakım yağı 100 ml/ }).click();
      await expect(dialog.getByText(/Stokta görünmüyor/)).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/takvim',
    name: 'OdemeAlUrun',
    heading: 'Takvim',
    setup: async (page) => {
      await checkoutDemo(page);
      await productRoutes(page);
    },
    act: async (page) => {
      await page.getByRole('button', { name: /^Selin Öztürk/ }).click();
      await page.getByRole('button', { name: 'Tamamla ve ödeme al' }).click();
      const dialog = page.getByRole('dialog', { name: 'Tamamla ve ödeme al' });
      await dialog.getByRole('button', { name: 'Ürün ekle' }).click();
      await dialog.getByLabel('Ürün adı veya barkodla ekle').fill('Onarıcı');
      await dialog.getByRole('button', { name: /^Onarıcı şampuan 250 ml/ }).click();
      await dialog.getByText('Kart', { exact: true }).click();
      await expect(dialog.getByLabel('Tutar')).toHaveValue('1.660');
      await settle(page);
    },
  },
  {
    path: '/kasa',
    name: 'KasaUrun',
    heading: 'Kasa',
    setup: (page) => cashDemo(page, { products: true }),
    act: (page) =>
      expect(
        page
          .getByRole('table', { name: 'Günün tahsilatları' })
          .getByText('Ürün satışı · El kremi 75 ml ×2'),
      ).toBeVisible(),
  },
  {
    path: '/kasa',
    name: 'UrunIade',
    heading: 'Kasa',
    setup: async (page) => {
      await cashDemo(page, { products: true });
      await productRoutes(page);
    },
    act: async (page) => {
      await page
        .getByRole('table', { name: 'Günün tahsilatları' })
        .getByText(/Onarıcı şampuan 250 ml ×1/)
        .click();
      const dialog = page.getByRole('dialog', { name: 'Ürün iadesi' });
      await dialog.getByLabel('İade nedeni').fill('Saçına uymadı');
      await expect(dialog.getByText(/15 → 16 adet/)).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/kasa',
    name: 'Kasa1199',
    heading: 'Kasa',
    setup: cashDemo,
    act: (page) => expect(page.getByRole('table', { name: 'Günün tahsilatları' })).toBeVisible(),
    viewport: { width: 1199, height: 900 },
  },
  {
    path: '/kasa',
    name: 'Kasa899',
    heading: 'Kasa',
    setup: cashDemo,
    act: (page) => expect(page.getByRole('table', { name: 'Günün tahsilatları' })).toBeVisible(),
    viewport: { width: 899, height: 1200 },
  },
  {
    path: '/kasa',
    name: 'KasaBos',
    heading: 'Kasa',
    setup: (page) => cashDemo(page, { empty: true }),
    act: (page) =>
      expect(page.getByRole('heading', { name: 'Bugün henüz tahsilat yok' })).toBeVisible(),
  },
  {
    path: '/paketler',
    name: 'Paketler',
    heading: 'Paketler',
    setup: packagesDemo,
    act: packageScreen,
  },
  {
    path: '/paketler',
    name: 'Paketler1199',
    heading: 'Paketler',
    setup: packagesDemo,
    act: packageScreen,
    viewport: { width: 1199, height: 900 },
  },
  {
    path: '/paketler',
    name: 'Paketler899',
    heading: 'Paketler',
    setup: packagesDemo,
    act: packageScreen,
    viewport: { width: 899, height: 1400 },
  },
  {
    path: '/paketler',
    name: 'PaketlerBos',
    heading: 'Paketler',
    setup: (page) => packagesDemo(page, { empty: true }),
    act: (page) =>
      expect(page.getByRole('heading', { name: 'Henüz paket tanımı yok' })).toBeVisible(),
  },
  {
    path: '/paketler',
    name: 'PaketOlustur',
    heading: 'Paketler',
    setup: packagesDemo,
    act: async (page) => {
      await packageScreen(page);
      await page.getByRole('button', { name: 'Paket oluştur' }).click();
      const dialog = page.getByRole('dialog', { name: 'Paket oluştur' });
      await dialog.getByLabel('Paket adı').fill('Manikür · 6 seans');
      await dialog.getByLabel('Fiyat').fill('1.700');
      await dialog.getByLabel('1. hizmet', { exact: true }).selectOption({ label: 'Manikür' });
      await dialog.getByLabel('Manikür seans sayısı').fill('6');
      await dialog.getByRole('button', { name: 'Hizmet ekle' }).click();
      await dialog.getByLabel('2. hizmet', { exact: true }).selectOption({ label: 'Kalıcı oje' });
      await dialog.getByLabel('Kalıcı oje seans sayısı').fill('2');
      await dialog.getByLabel('Satış primi').fill('10');
      await settle(page);
    },
  },
  {
    path: '/paketler',
    name: 'PaketSat',
    heading: 'Paketler',
    setup: packagesDemo,
    act: async (page) => {
      await packageScreen(page);
      await page.getByRole('button', { name: 'Müşteriye paket sat' }).click();
      const dialog = page.getByRole('dialog', { name: 'Müşteriye paket sat' });
      await dialog.getByRole('searchbox', { name: 'Müşteri ara' }).fill('Melis');
      await dialog.getByRole('button', { name: /Melis Tunç/ }).click();
      await dialog.getByLabel('Paket').selectOption({ label: 'Manikür' });
      await expect(
        dialog.getByRole('button', { name: '1.700 ₺ al ve paketi tanımla' }),
      ).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/musteriler',
    name: 'Musteriler',
    heading: 'Müşteriler',
    setup: customersDemo,
    act: customerTable,
  },
  {
    path: '/musteriler',
    name: 'TabletDikeyMusteriler',
    heading: 'Müşteriler',
    setup: customersDemo,
    act: customerTable,
    viewport: { width: 768, height: 1024 },
  },
  {
    path: '/musteriler',
    name: 'TabletDikeyMusteriler899',
    heading: 'Müşteriler',
    setup: customersDemo,
    act: customerTable,
    viewport: { width: 899, height: 1100 },
  },
  {
    path: '/musteriler',
    name: 'MusterilerBos',
    heading: 'Müşteriler',
    setup: (page) => customersDemo(page, { empty: true }),
    act: (page) =>
      expect(page.getByRole('heading', { name: 'Henüz müşteriniz yok' })).toBeVisible(),
  },
  {
    path: '/musteriler?filtre=tekrar-zamani',
    name: 'MusterilerTekrar',
    heading: 'Müşteriler',
    setup: customersDemo,
    act: (page) =>
      expect(page.getByRole('table', { name: 'Tekrar zamanı gelen müşteriler' })).toBeVisible(),
  },
  {
    path: '/musteriler?filtre=tekrar-zamani',
    name: 'TabletDikeyMusterilerTekrar899',
    heading: 'Müşteriler',
    setup: customersDemo,
    act: (page) =>
      expect(page.getByRole('table', { name: 'Tekrar zamanı gelen müşteriler' })).toBeVisible(),
    viewport: { width: 899, height: 1100 },
  },
  {
    path: '/musteriler?filtre=tekrar-zamani',
    name: 'MusterilerTekrarBos',
    heading: 'Müşteriler',
    setup: (page) => customersDemo(page, { rebookEmpty: true }),
    act: (page) =>
      expect(page.getByRole('heading', { name: 'Tekrar zamanı gelen müşteri yok' })).toBeVisible(),
  },
  {
    path: '/musteriler?q=Kaan%20Y%C4%B1l&filtre=duzenli',
    name: 'MusterilerAramaYok',
    heading: 'Müşteriler',
    setup: customersDemo,
    act: (page) => expect(page.getByRole('heading', { name: /için sonuç yok$/ })).toBeVisible(),
  },
  {
    path: '/musteriler',
    name: 'MusteriEkle',
    heading: 'Müşteriler',
    // WhatsApp ve SMS açık (canlıdaki durum): not "müşteri SMS'i … seçebilir" der (H-07 K3).
    setup: (page) => customersDemo(page, { smsEnabled: true }),
    act: async (page) => {
      await page.getByRole('button', { name: 'Müşteri ekle' }).click();
      const dialog = page.getByRole('dialog', { name: 'Müşteri ekle' });
      await dialog.getByLabel('Ad soyad').fill('Gizem Arslan');
      await dialog.getByLabel('Cep telefonu').fill('0535 881 40 09');
      await dialog.getByRole('button', { name: 'Müşteriyi ekle' }).click();
      await expect(dialog.getByRole('button', { name: 'Mevcut kartı aç' })).toBeVisible();
      await expect(dialog.getByText(/Gizem Arslan, 3 ziyaret/)).toBeVisible();
      await page.waitForFunction(() =>
        document.getAnimations().every((animation) => animation.playState !== 'running'),
      );
    },
  },
  {
    path: `/musteriler/${demoCustomerId}`,
    name: 'MusteriKarti',
    heading: 'Selin Öztürk',
    setup: async (page) => {
      await customersDemo(page);
      await loyaltyDemo(page);
    },
    act: async (page) => {
      await expect(page.getByRole('table', { name: 'Randevular' })).toBeVisible();
      await expect(page.getByRole('region', { name: 'Sadakat kartı' })).toBeVisible();
    },
  },
  {
    path: `/musteriler/${demoCustomerId}`,
    name: 'SadakatDuzelt',
    heading: 'Selin Öztürk',
    setup: async (page) => {
      await customersDemo(page);
      await loyaltyDemo(page);
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'Damgayı düzelt' }).click();
      const dialog = page.getByRole('dialog', { name: 'Damgayı düzelt' });
      await dialog.getByRole('button', { name: 'Bir artır' }).click();
      await dialog.getByRole('textbox', { name: 'Neden' }).fill('Kâğıt karttaki damgalar');
      await expect(dialog.getByText('9/10 damga')).toBeVisible();
      await page.waitForFunction(() =>
        document.getAnimations().every((animation) => animation.playState !== 'running'),
      );
    },
  },
  // T-140: "SMS gönder" penceresi tasarımda yok (Modal + Radio deseni); tasarıma eklenince karşılaştırılır.
  {
    path: `/musteriler/${demoCustomerId}`,
    name: 'MusteriKartiSms',
    heading: 'Selin Öztürk',
    setup: async (page) => {
      // Elle SMS yalnız SMS kanalı açıkken sunulur (T-176 (8)).
      await customersDemo(page, { smsEnabled: true });
      await page.route(/\/api\/v1\/manage\/customers\/[^/?]+\/sms$/, (route) =>
        route.fulfill({
          json: {
            creditBalance: 842,
            templates: [
              {
                template: 'AppointmentReminder',
                available: true,
                appointmentId: '0193a1b2-7c4d-7e00-9a11-3f5e2a6b8c01',
                appointmentStartUtc: '2026-11-27T11:30:00Z',
                timeZone: 'Europe/Istanbul',
                credits: 1,
                previewText:
                  "Hatırlatma: Cum 27 Kas 14:30'da Kuaför Defne'de randevunuz var. Değişiklik için: omvila.com/r/K7M2Q9XA",
              },
              {
                template: 'AppointmentLink',
                available: true,
                appointmentId: '0193a1b2-7c4d-7e00-9a11-3f5e2a6b8c01',
                appointmentStartUtc: '2026-11-27T11:30:00Z',
                timeZone: 'Europe/Istanbul',
                credits: 1,
                previewText:
                  'Kuaför Defne: Cum 27 Kas 14:30 randevunuzun ayrıntısı, değişiklik ve iptal: omvila.com/r/K7M2Q9XA',
              },
              {
                template: 'DepositReminder',
                available: false,
                unavailableReason: 'NoEligibleAppointment',
              },
            ],
          },
        }),
      );
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'SMS gönder' }).click();
      const dialog = page.getByRole('dialog', { name: 'SMS gönder' });
      await expect(dialog.getByText(/Hatırlatma: Cum 27 Kas/)).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/bekleme',
    name: 'BeklemeListesi',
    heading: 'Bekleme listesi',
    setup: queuesDemo,
    act: (page) => expect(page.getByText('Perşembe 11:00 boşaldı.')).toBeVisible(),
  },
  {
    path: '/bekleme',
    name: 'BeklemeListesiBos',
    heading: 'Bekleme listesi',
    setup: (page) => queuesDemo(page, { empty: true }),
    act: (page) => expect(page.getByRole('heading', { name: 'Bekleme listesi boş' })).toBeVisible(),
  },
  {
    path: '/takvim/kapida-sira',
    name: 'KapidaSira',
    heading: 'Kapıda sıra',
    setup: queuesDemo,
    act: (page) => expect(page.getByRole('table', { name: 'Sıradakiler' })).toBeVisible(),
  },
  {
    path: '/takvim/kapida-sira',
    name: 'KapidaSiraBos',
    heading: 'Kapıda sıra',
    setup: (page) => queuesDemo(page, { empty: true }),
    act: (page) => expect(page.getByRole('heading', { name: 'Sırada kimse yok' })).toBeVisible(),
  },
  // Dilim 5 (T-99): değerlendirmeler, müşteri kartı sekmeleri ve kayıt işlemleri, CSV içe aktarma, KVKK.
  {
    path: '/degerlendirmeler',
    name: 'Degerlendirmeler',
    heading: 'Değerlendirmeler',
    setup: reviewsDemo,
    act: (page) =>
      expect(page.getByRole('article', { name: 'Ece Koç değerlendirmesi' })).toBeVisible(),
  },
  {
    path: '/degerlendirmeler?filtre=tumu',
    name: 'DegerlendirmelerTumu',
    heading: 'Değerlendirmeler',
    setup: reviewsDemo,
    act: (page) => expect(page.getByText('Yanıtınız · Defne Kaya')).toBeVisible(),
  },
  {
    path: '/degerlendirmeler',
    name: 'Degerlendirmeler899',
    heading: 'Değerlendirmeler',
    setup: reviewsDemo,
    act: (page) =>
      expect(page.getByRole('article', { name: 'Ece Koç değerlendirmesi' })).toBeVisible(),
    viewport: { width: 899, height: 1200 },
  },
  {
    path: '/degerlendirmeler',
    name: 'DegerlendirmelerBos',
    heading: 'Değerlendirmeler',
    setup: (page) => reviewsDemo(page, { empty: true }),
    act: (page) =>
      expect(page.getByRole('heading', { name: 'Henüz değerlendirme yok' })).toBeVisible(),
  },
  {
    path: `/musteriler/${demoCustomerId}`,
    name: 'MusteriKartiPaketler',
    heading: 'Selin Öztürk',
    setup: customersDemo,
    act: async (page) => {
      await expect(page.getByText('seans kaldı · 31 Ara')).toBeVisible();
      await page.getByRole('tab', { name: 'Paketler' }).click();
      await expect(page.getByRole('table', { name: 'Paketler' })).toBeVisible();
    },
  },
  {
    path: `/musteriler/${demoCustomerId}`,
    name: 'MusteriKartiOdemeler',
    heading: 'Selin Öztürk',
    setup: customersDemo,
    act: async (page) => {
      await page.getByRole('tab', { name: 'Ödemeler' }).click();
      await expect(page.getByRole('table', { name: 'Ödemeler' })).toBeVisible();
    },
  },
  {
    path: `/musteriler/${demoCustomerId}`,
    name: 'MusteriKartiDegerlendirmeler',
    heading: 'Selin Öztürk',
    setup: customersDemo,
    act: async (page) => {
      await page.getByRole('tab', { name: 'Değerlendirmeler' }).click();
      await expect(
        page.getByRole('article', { name: 'Selin Öztürk değerlendirmesi' }),
      ).toBeVisible();
    },
  },
  {
    path: `/musteriler/${demoCustomerId}`,
    name: 'MusteriBirlestir',
    heading: 'Selin Öztürk',
    setup: customersDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Başka kayıtla birleştir' }).click();
      const dialog = page.getByRole('dialog', { name: 'Kayıtları birleştir' });
      await dialog.getByRole('searchbox', { name: 'Birleşecek kaydı ara' }).fill('Derya');
      await dialog.getByRole('button', { name: /Derya Şahin/ }).click();
      await expect(dialog.getByRole('region', { name: 'Birleşecek kayıt' })).toContainText('6');
      await settle(page);
    },
  },
  {
    path: `/musteriler/${demoCustomerId}`,
    name: 'MusteriSil',
    heading: 'Selin Öztürk',
    setup: customersDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'KVKK silme talebi' }).click();
      const dialog = page.getByRole('dialog', { name: 'KVKK silme talebi' });
      await expect(dialog.getByText('12 randevu, 9 ödeme')).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/musteriler',
    name: 'MusteriIceAktar',
    heading: 'Müşteriler',
    setup: customersDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'İçe aktar' }).click();
      const dialog = page.getByRole('dialog', { name: 'Müşterileri içe aktar' });
      await dialog.getByLabel('CSV dosyası').setInputFiles({
        name: 'musteriler-eski-program.csv',
        mimeType: 'text/csv',
        buffer: Buffer.from('Ad;Telefon\n'),
      });
      await expect(dialog.getByRole('button', { name: '1.242 kaydı içe aktar' })).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/raporlar',
    name: 'Raporlar',
    heading: 'Raporlar ve prim',
    setup: (page) => reportsDemo(page),
    act: (page) =>
      expect(
        page.getByRole('region', { name: 'Personel ve prim' }).getByText('15.665 ₺'),
      ).toBeVisible(),
  },
  {
    path: '/raporlar',
    name: 'Raporlar1199',
    heading: 'Raporlar ve prim',
    setup: (page) => reportsDemo(page),
    act: (page) =>
      expect(
        page.getByRole('region', { name: 'Personel ve prim' }).getByText('15.665 ₺'),
      ).toBeVisible(),
    viewport: { width: 1199, height: 900 },
  },
  {
    path: '/raporlar',
    name: 'Raporlar899',
    heading: 'Raporlar ve prim',
    setup: (page) => reportsDemo(page),
    act: (page) =>
      expect(
        page.getByRole('region', { name: 'Personel ve prim' }).getByText('15.665 ₺'),
      ).toBeVisible(),
    viewport: { width: 899, height: 1100 },
  },
  {
    path: '/raporlar',
    name: 'RaporlarBos',
    heading: 'Raporlar ve prim',
    setup: (page) => reportsDemo(page, true),
    act: (page) =>
      expect(page.getByRole('heading', { name: 'Rapor için henüz veri yok' })).toBeVisible(),
  },
  {
    path: '/primim',
    name: 'Primim',
    heading: 'Primim',
    setup: myCommissionDemo,
    act: (page) =>
      expect(
        page.getByRole('region', { name: 'Son primler' }).getByText('Buse Kaya'),
      ).toBeVisible(),
  },
  {
    path: '/ayarlar/kvkk',
    name: 'AyarlarKvkk',
    heading: 'Ayarlar',
    setup: customersDemo,
    act: kvkkScreen,
  },
  {
    path: '/ayarlar/kvkk',
    name: 'AyarlarKvkk899',
    heading: 'Ayarlar',
    setup: customersDemo,
    act: kvkkScreen,
    viewport: { width: 899, height: 1100 },
  },
  {
    path: '/ayarlar/roller',
    name: 'AyarlarRoller',
    heading: 'Ayarlar',
    setup: rolesDemo,
    act: rolesScreen,
  },
  {
    path: '/ayarlar/roller',
    name: 'AyarlarRoller899',
    heading: 'Ayarlar',
    setup: rolesDemo,
    act: rolesScreen,
    viewport: { width: 899, height: 1100 },
  },
  {
    path: '/personel',
    name: 'PersonelGoogle',
    heading: 'Personel',
    setup: staffServicesDemo,
    act: (page) => expect(page.getByText('Google Takvim · bağlı')).toBeVisible(),
  },
  {
    path: '/ayarlar/abonelik',
    name: 'AyarlarAbonelik',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page, true, 'paid'),
    act: (page) =>
      expect(
        page.getByRole('region', { name: 'Faturalar' }).getByText('OMV-2026-000121'),
      ).toBeVisible(),
  },
  {
    path: '/ayarlar/abonelik',
    name: 'AyarlarAbonelikTanimsiz',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page, false),
    act: (page) =>
      expect(
        page
          .getByRole('region', { name: 'Havale / EFT ile öde' })
          .getByText(/OMVILA hesap bilgisi henüz tanımlı değil/),
      ).toBeVisible(),
  },
  {
    path: '/ayarlar/abonelik',
    name: 'AyarlarAbonelik899',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page, true, 'paid'),
    act: (page) =>
      expect(
        page.getByRole('region', { name: 'Faturalar' }).getByText('OMV-2026-000121'),
      ).toBeVisible(),
    viewport: { width: 899, height: 1300 },
  },
  {
    path: '/ayarlar/abonelik',
    name: 'AyarlarAbonelikPlanYok',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page, true, 'missing'),
    act: (page) => expect(page.getByText('Önce planınızı seçin')).toBeVisible(),
  },
  {
    path: '/ayarlar/abonelik',
    name: 'AyarlarAbonelikPlanYok1199',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page, true, 'missing'),
    act: (page) => expect(page.getByText('Önce planınızı seçin')).toBeVisible(),
    viewport: { width: 1199, height: 860 },
  },
  {
    path: '/ayarlar/abonelik',
    name: 'AyarlarAbonelikPlanSecili',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page, true, 'selected'),
    act: (page) =>
      expect(page.getByRole('region', { name: 'Planınız' }).getByText(/Ayda 1\.290/)).toBeVisible(),
  },
  {
    path: '/ayarlar/abonelik',
    name: 'PlanSec',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page, true, 'missing'),
    act: planSelectScreen,
  },
  {
    path: '/ayarlar/abonelik',
    name: 'PlanSec899',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page, true, 'missing'),
    act: planSelectScreen,
    viewport: { width: 899, height: 1100 },
  },
  {
    path: '/ayarlar/abonelik',
    name: 'HavaleBildir',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page),
    act: async (page) => {
      await page.getByRole('button', { name: 'Havaleyi bildir (dekont isteğe bağlı)' }).click();
      await expect(page.getByRole('dialog', { name: 'Havaleyi bildir' })).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/ayarlar/bildirimler',
    name: 'KontorAl',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page),
    act: async (page) => {
      await page.getByRole('button', { name: 'Kontör al' }).first().click();
      const dialog = page.getByRole('dialog', { name: 'Kontör al' });
      await expect(dialog.getByText('20.000 kontör')).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/ayarlar/bildirimler',
    name: 'KontorAlHavale',
    heading: 'Ayarlar',
    setup: (page) => subscriptionDemo(page),
    act: async (page) => {
      await page.getByRole('button', { name: 'Kontör al' }).first().click();
      const dialog = page.getByRole('dialog', { name: 'Kontör al' });
      await dialog.getByRole('radio', { name: /Orta/ }).check();
      await dialog.getByRole('button', { name: 'Havale bilgisini göster' }).click();
      await expect(dialog.getByText('KNT-KD-1125')).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/',
    name: 'GenelBakisGecikti',
    heading: 'İyi günler, Defne',
    setup: async (page) => {
      await overviewDemo(page);
      await subscriptionSession(page, {
        status: 'PastDue',
        trialEndsOn: null,
        pastDueSince: '2026-11-23',
        readOnlyOn: '2026-11-30',
      });
    },
    act: (page) =>
      expect(page.getByRole('status').filter({ hasText: 'Abonelik ödemesi' })).toContainText(
        '3. gün',
      ),
  },
  {
    path: '/takvim',
    name: 'TakvimSaltOkunur',
    heading: 'Takvim',
    setup: async (page) => {
      await calendarDemo(page);
      await subscriptionSession(page, {
        status: 'ReadOnly',
        trialEndsOn: null,
        pastDueSince: '2026-11-18',
        readOnlyOn: null,
      });
    },
    act: async (page) => {
      await dayCalendar(page);
      await expect(page.getByRole('button', { name: 'Randevu ekle', exact: true })).toBeDisabled();
      // T-125 (8): salt okunurda boş dilimler buton değildir.
      await expect(page.getByRole('button', { name: /^Randevu ekle: / })).toHaveCount(0);
    },
  },
  // T-129: kenar menüdeki kullanıcı satırından açılan profil menüsü (kimlik, tema, "Oturumu kapat").
  {
    path: '/',
    name: 'ProfilMenu',
    heading: 'İyi günler, Defne',
    setup: overviewDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Profil menüsü' }).click();
      const menu = page.getByRole('menu', { name: 'Profil menüsü' });
      await expect(menu.getByRole('menuitem', { name: 'Oturumu kapat' })).toBeVisible();
      await settle(page);
    },
  },
  // Tasarım-eşitlemede görüntüsü eksik kalanlar (docs/tasarim-esitleme.md). Pencereli ekranlarda yükseklik tasarım
  // görüntüsününki. Durumlar çekilmez: tasarım sistemi katalog sayfası, uygulamada tek ekran karşılığı yok (desenler
  // kendi ekranlarında görünür).
  {
    path: '/giris',
    name: 'Giris',
    heading: 'Panele giriş',
    setup: loginDemo,
    act: (page) => page.getByLabel('Cep telefonu').fill('0532 418 77 05'),
  },
  {
    path: '/giris',
    name: 'GirisKod',
    heading: 'Panele giriş',
    setup: loginDemo,
    act: async (page) => {
      await page.getByLabel('Cep telefonu').fill('0532 418 77 05');
      await page.getByRole('button', { name: 'Doğrulama kodu gönder' }).click();
      await expect(page.getByRole('heading', { level: 1, name: 'Kodu girin' })).toBeVisible();
      await page.getByLabel('Doğrulama kodu, hane 1').click();
      await page.keyboard.type('4821');
    },
  },
  {
    path: '/',
    name: 'KayitKurulum',
    heading: 'Hoş geldiniz, Defne',
    setup: (page) => onboardingDemo(page, demoNow),
    act: (page) => expect(page.getByText('1 / 5 tamamlandı')).toBeVisible(),
  },
  // Tasarımda sabah ("Günaydın"): saat 09:30.
  {
    path: '/',
    name: 'GenelBakisBos',
    heading: 'Günaydın, Defne',
    setup: (page) => firstWeekDemo(page, '2026-11-25T09:30:00+03:00'),
    act: (page) =>
      expect(
        page.getByRole('heading', { name: 'İlk online randevunuz için bağlantınızı paylaşın' }),
      ).toBeVisible(),
  },
  {
    path: '/',
    name: 'TabletGenel',
    heading: 'İyi günler, Defne',
    setup: overviewDemo,
    act: (page) => expect(page.getByText('2 online talep onay bekliyor')).toBeVisible(),
    viewport: { width: 1024, height: 768 },
  },
  // Tasarımdaki "Pazartesi, 24 Kasım" (2026'da 24 Kasım Salı): pazartesi 23 Kasım.
  {
    path: '/takvim?tarih=2026-11-23',
    name: 'TakvimBos',
    heading: 'Takvim',
    setup: (page) => emptyDayDemo(page, '2026-11-23'),
    act: (page) =>
      expect(page.getByRole('heading', { name: 'Pazartesi çalışma saati yok' })).toBeVisible(),
  },
  {
    path: '/takvim',
    name: 'TekrarIptal',
    heading: 'Takvim',
    setup: calendarDemo,
    act: async (page) => {
      await page.getByRole('button', { name: /^Derya Şahin/ }).click();
      await page
        .getByRole('dialog', { name: 'Randevu · #A-20476 · Telefonla' })
        .getByRole('button', { name: /^Randevuyu iptal et/ })
        .click();
      const dialog = page.getByRole('dialog', { name: 'Tekrarlayan randevuyu iptal et' });
      await expect(dialog.getByText('Bu ve sonraki randevular')).toBeVisible();
      await settle(page);
    },
    viewport: { width: 1440, height: 1040 },
  },
  {
    path: '/hizmetler',
    name: 'HizmetlerBos',
    heading: 'Hizmetler',
    setup: (page) => servicesDemo(page, { empty: true }),
    act: (page) => expect(page.getByText('Kuaför hazır listesi')).toBeVisible(),
  },
  {
    path: '/hizmetler',
    name: 'HizmetEkle',
    heading: 'Hizmetler',
    setup: (page) => servicesDemo(page, { depositAvailable: true }),
    act: async (page) => {
      await page.getByRole('button', { name: 'Hizmet ekle', exact: true }).click();
      const dialog = page.getByRole('dialog', { name: 'Hizmet ekle' });
      await dialog.getByLabel('Hizmet adı').fill('Balyaj');
      await dialog.getByLabel('Kategori').selectOption({ label: 'Renk' });
      await dialog.getByLabel('Fiyat', { exact: true }).fill('2.800');
      await dialog.getByText('En az', { exact: true }).click();
      await dialog.getByLabel('Açıklama (isteğe bağlı)').fill('Uzunluğa göre değişir, prova dahil');
      await dialog.getByRole('checkbox', { name: 'Mert Demir' }).uncheck();
      await dialog.getByLabel('Kapora', { exact: true }).selectOption({ label: 'Her zaman iste' });
      await dialog.getByText('Yüzde', { exact: true }).click();
      await dialog.getByLabel('Kapora tutarı').fill('30');
      await dialog.getByLabel('En az ön bildirim').fill('2');
      await dialog.getByLabel('En ileri tarih').fill('60');
      await dialog.getByLabel('Tampon süre').fill('15');
      for (const [name, minutes, waiting] of [
        ['Uygulama', '45', false],
        ['Bekleme', '40', true],
        ['Yıkama ve fön', '35', false],
      ] as const) {
        await dialog.getByRole('button', { name: 'Aşama', exact: true }).click();
        await dialog.getByLabel('Aşama adı').fill(name);
        await dialog.getByLabel('Aşama süresi').fill(minutes);
        if (waiting) await dialog.getByLabel('Bekleme (personel müsait)').check();
        await dialog.getByRole('button', { name: 'Aşamayı ekle' }).click();
      }
      // Pencere içeriği başa döner (aşama ekleyince sona kaymıştı).
      await dialog.getByLabel('Hizmet adı').focus();
      await settle(page);
    },
    viewport: { width: 1440, height: 1180 },
  },
  {
    path: '/hizmetler',
    name: 'HizmetlerPasif',
    heading: 'Hizmetler',
    setup: (page) => servicesDemo(page, { inactive: true }),
    act: async (page) => {
      await page.getByRole('button', { name: /^Pasif/ }).click();
      await expect(page.getByRole('button', { name: 'Perma hizmetini etkinleştir' })).toBeVisible();
    },
  },
  {
    path: '/hizmetler',
    name: 'HizmetDuzenle',
    heading: 'Hizmetler',
    setup: serviceInUseDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Keratin düzenle' }).click();
      const dialog = page.getByRole('dialog', { name: 'Hizmeti düzenle' });
      await expect(dialog.getByRole('button', { name: 'Hizmeti pasifleştir' })).toBeVisible();
      await settle(page);
    },
    viewport: { width: 1440, height: 1240 },
  },
  {
    path: '/hizmetler',
    name: 'HizmetPasif',
    heading: 'Hizmetler',
    setup: serviceInUseDemo,
    act: (page) => openDeactivation(page, 'Fön'),
  },
  {
    path: '/hizmetler',
    name: 'HizmetPasifEngel',
    heading: 'Hizmetler',
    setup: serviceInUseDemo,
    act: async (page) => {
      await openDeactivation(page, 'Fön');
      await page.getByRole('button', { name: 'Pasifleştir', exact: true }).click();
      await expect(page.getByRole('dialog', { name: 'Fön kullanımda' })).toBeVisible();
      await expect(page.getByText('7 seans · 3 müşteri')).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/hizmetler',
    name: 'KategoriEkle',
    heading: 'Hizmetler',
    setup: servicesDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Kategori ekle', exact: true }).click();
      await page
        .getByRole('dialog', { name: 'Kategori ekle' })
        .getByLabel('Kategori adı')
        .fill('Makyaj');
      await settle(page);
    },
  },
  {
    path: '/personel',
    name: 'PersonelBos',
    heading: 'Personel',
    setup: async (page) => {
      await page.clock.setFixedTime(demoNow);
      await ownerOnlyStaffDemo(page);
    },
    act: (page) => expect(page.getByRole('heading', { name: 'Ekibinizi ekleyin' })).toBeVisible(),
  },
  {
    path: '/personel',
    name: 'PersonelEkle',
    heading: 'Personel',
    setup: async (page) => {
      await servicesDemo(page);
      await twoBranchSession(page);
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'Personel ekle' }).first().click();
      const drawer = page.getByRole('dialog', { name: 'Personel ekle' });
      await drawer.getByRole('textbox', { name: 'Ad soyad' }).fill('Deniz Kara');
      await drawer.getByRole('textbox', { name: 'Cep telefonu' }).fill('0538 274 19 05');
      await drawer.getByRole('textbox', { name: 'Unvan' }).fill('Renk uzmanı');
      await drawer.getByRole('radio', { name: 'Renk 5' }).check({ force: true });
      for (const service of ['Saç kesimi', 'Fön', 'Keratin']) {
        await drawer.getByRole('checkbox', { name: new RegExp(`^${service}`) }).check();
      }
      await drawer.getByRole('checkbox', { name: /^Kadıköy/ }).check();
      await drawer.getByLabel('Hizmet primi').fill('22');
      await drawer.getByRole('textbox', { name: 'Ad soyad' }).focus();
      await settle(page);
    },
    viewport: { width: 1440, height: 1160 },
  },
  {
    // #489: seçili kişinin "Düzenle"si; telefon değişince uyarı ve davet seçeneği (T-182).
    path: '/personel',
    name: 'PersonelDuzenle',
    heading: 'Personel',
    setup: async (page) => {
      await servicesDemo(page);
    },
    act: async (page) => {
      const cards = page.getByRole('list', { name: 'Personel' });
      await cards.getByRole('button', { name: /^Mert Demir/ }).click();
      await cards.getByRole('button', { name: 'Düzenle' }).click();
      const drawer = page.getByRole('dialog', { name: 'Personeli düzenle' });
      await drawer.getByRole('textbox', { name: 'Cep telefonu' }).fill('0538 274 19 06');
      await drawer.getByRole('radio', { name: 'Renk 2' }).check({ force: true });
      await drawer.getByLabel('Hizmet primi').fill('22');
      await drawer.getByRole('textbox', { name: 'Ad soyad' }).focus();
      await settle(page);
    },
    viewport: { width: 1440, height: 1160 },
  },
  {
    path: '/personel',
    name: 'IzinEkle',
    heading: 'Personel',
    setup: async (page) => {
      await page.clock.setFixedTime(demoNow);
      await timeOffDemo(page);
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'İzin ve tatil' }).click();
      const dialog = page.getByRole('dialog', { name: 'İzin veya tatil ekle' });
      await dialog.getByLabel('Başlangıç').fill('2026-12-02');
      await dialog.getByLabel('Bitiş').fill('2026-12-04');
      await expect(dialog.getByText(/5 randevusu var/)).toBeVisible();
      await expect(
        dialog.getByRole('button', { name: 'İzni kaydet ve randevulara bak' }),
      ).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/ayarlar/sube',
    name: 'SubeEkle',
    heading: 'Ayarlar',
    setup: ownerScreen,
    act: async (page) => {
      await page.getByRole('button', { name: 'Şube ekle' }).click();
      const dialog = page.getByRole('dialog', { name: 'Şube ekle' });
      await dialog.getByLabel('Şube adı').fill('Moda Sahil');
      await dialog.getByLabel('Şube telefonu').fill('0216 330 40 40');
      await dialog.getByLabel('Adres').fill('Moda Cad. 120');
      await dialog.getByLabel('İlçe').fill('Kadıköy');
      await dialog.getByLabel('İl', { exact: true }).fill('İstanbul');
      await settle(page);
    },
    viewport: { width: 1440, height: 1040 },
  },
];

/**
 * Kırpma ekranları (FotografKirp, LogoKirp, GaleriKirp; T-159 (7), T-160 (9), T-165 (4)) için tarayıcıda çizilen deneme resmi: gerçek
 * fotoğraf yok; renkler sayfanın tokenlarından.
 */
async function pickTestImage(page: Page, kind: 'photo' | 'logo' | 'gallery') {
  const photo = kind !== 'logo';
  const base64 = await page.evaluate(
    (mode) => {
      const token = (name: string) =>
        getComputedStyle(document.documentElement).getPropertyValue(name).trim();
      const canvas = document.createElement('canvas');
      canvas.width = 1200;
      canvas.height = mode === 'photo' ? 900 : 300;
      const context = canvas.getContext('2d');
      if (!context) throw new Error('canvas');
      if (mode === 'photo') {
        context.fillStyle = token('--blok-kum');
        context.fillRect(0, 0, 1200, 900);
        context.fillStyle = token('--zemin-marka');
        context.beginPath();
        context.arc(600, 340, 160, 0, Math.PI * 2);
        context.fill();
        context.beginPath();
        context.ellipse(600, 900, 330, 330, 0, Math.PI, 0);
        context.fill();
      } else {
        context.fillStyle = token('--zemin-marka');
        context.beginPath();
        context.roundRect(0, 0, 300, 300, 60);
        context.fill();
        context.fillStyle = token('--metin-ters');
        context.font = '800 110px sans-serif';
        context.textAlign = 'center';
        context.fillText('KA', 150, 190);
        context.fillStyle = token('--metin');
        context.textAlign = 'left';
        context.font = '800 130px sans-serif';
        context.fillText('Kuaför Alya', 340, 200);
      }

      return canvas.toDataURL(mode === 'photo' ? 'image/jpeg' : 'image/png').split(',')[1] ?? '';
    },
    photo ? 'photo' : 'logo',
  );
  const input =
    kind === 'gallery'
      ? page.getByLabel('Galeri fotoğrafı dosyası')
      : page.locator('input[type="file"]').first();
  await input.setInputFiles({
    name: photo ? 'fotograf.jpg' : 'logo.png',
    mimeType: photo ? 'image/jpeg' : 'image/png',
    buffer: Buffer.from(base64, 'base64'),
  });
  const dialog = page.getByRole('dialog', {
    name: photo ? 'Fotoğrafı kırpın' : 'Logoyu kırpın',
  });
  await expect(dialog.getByRole('button', { name: 'Kaydet' })).toBeEnabled();
  await settle(page);
}

/** Pencerenin açılış hareketi bitsin. */
/** Hizmeti düzenle penceresinden pasifleştirme onayı (HizmetPasif). */
async function openDeactivation(page: Page, name: string) {
  await page.getByRole('button', { name: `${name} düzenle` }).click();
  await page.getByRole('button', { name: 'Hizmeti pasifleştir' }).click();
  await expect(page.getByRole('dialog', { name: `${name} pasifleştirilsin mi?` })).toBeVisible();
  await settle(page);
}

async function settle(page: Page) {
  await page.waitForFunction(() =>
    document.getAnimations().every((animation) => animation.playState !== 'running'),
  );
}

for (const theme of ['light', 'dark'] as const) {
  for (const screen of screens) {
    test(`${screen.name} (${theme === 'light' ? 'açık' : 'koyu'})`, async ({ page }) => {
      const errors: string[] = [];
      page.on('pageerror', (error) => errors.push(error.message));
      if (screen.viewport) await page.setViewportSize(screen.viewport);
      await page.emulateMedia({ colorScheme: theme });
      await page.addInitScript((value) => {
        try {
          localStorage.setItem('omvila.tema', value);
        } catch {
          // Depolama kapalıysa sistem teması kullanılır.
        }
      }, theme);
      await screen.setup?.(page);
      await page.goto(screen.path);
      await expect(page.getByRole('heading', { level: 1, name: screen.heading })).toBeVisible();
      await screen.act?.(page);
      await fullPageShot(page, `${screen.name}${theme === 'dark' ? 'Koyu' : ''}`);
      expect(errors).toEqual([]);
    });
  }
}

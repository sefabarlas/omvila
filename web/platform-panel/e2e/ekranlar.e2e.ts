import { expect, test } from '@playwright/test';
import type { Page } from '@playwright/test';
import {
  appVersionsDemo,
  auditDemo,
  bankDemo,
  closureQueueDemo,
  defneNoticeId,
  emptyQueueDemo,
  noticeDetailDemo,
  plansDemo,
  queueDemo,
  subscriptionsDemo,
} from './approvals-demo';
import {
  brandDetailDemo,
  brandsDemo,
  brandStatusDemo,
  demoBrandId,
  emptyUsageDemo,
  newBrandDemo,
  noSessionsDemo,
  overviewDemo,
  sessionsDemo,
  usageDemo,
} from './platform-demo';
import { asAdmin } from './support';

// Görsel karşılaştırma (test-stratejisi.md): ekranların açık ve koyu görüntüleri e2e-results/ekranlar altına yazılır;
// tasarım görüntüleriyle (design/ekranlar/platform-paneli) yan yana insan gözüyle karşılaştırılır. Otomatik piksel
// karşılaştırması yok. Prism oturum örneği Destek rolüdür (tasarımdaki gibi kilitli butonlar); Yönetici ayrıca çekilir.
interface ScreenCase {
  path: string;
  name: string;
  heading: string;
  setup?: (page: Page) => Promise<void>;
  act?: (page: Page) => Promise<void>;
  viewport?: { width: number; height: number };
}

const screens: ScreenCase[] = [
  {
    path: '/',
    name: 'Main',
    heading: 'Platform',
    setup: overviewDemo,
    act: (page) => expect(page.getByText('Dyt. Ece Arslan')).toBeVisible(),
  },
  {
    path: '/',
    name: 'Main1199',
    heading: 'Platform',
    setup: overviewDemo,
    act: (page) => expect(page.getByText('Dyt. Ece Arslan')).toBeVisible(),
    viewport: { width: 1199, height: 900 },
  },
  {
    path: '/',
    name: 'Main899',
    heading: 'Platform',
    setup: overviewDemo,
    act: (page) => expect(page.getByText('Dyt. Ece Arslan')).toBeVisible(),
    viewport: { width: 899, height: 1200 },
  },
  {
    path: '/markalar',
    name: 'PMarkalar',
    heading: 'Markalar',
    setup: brandsDemo,
    act: (page) => expect(page.getByText('Saç Atölyesi')).toBeVisible(),
  },
  {
    path: `/markalar/${demoBrandId}`,
    name: 'PMarkaDetay',
    heading: 'Kuaför Defne',
    setup: brandDetailDemo,
    act: async (page) => {
      await expect(page.getByText('Bu görüntüleme denetim kaydına yazıldı.')).toBeVisible();
      await expect(page.getByRole('button', { name: 'Kontör ekle' })).toBeDisabled();
      await expect(page.getByRole('button', { name: 'Planı değiştir' })).toBeDisabled();
    },
  },
  {
    path: `/markalar/${demoBrandId}`,
    name: 'PMarkaDetayYonetici',
    heading: 'Kuaför Defne',
    setup: async (page) => {
      await asAdmin(page);
      await brandDetailDemo(page);
    },
    act: async (page) => {
      await expect(page.getByRole('button', { name: 'Kontör ekle' })).toBeEnabled();
      await expect(page.getByText(/yönetici yetkisi ister/)).toHaveCount(0);
    },
  },
  {
    path: `/markalar/${demoBrandId}`,
    name: 'PMarkaDetayKontorEkle',
    heading: 'Kuaför Defne',
    setup: async (page) => {
      await asAdmin(page);
      await brandDetailDemo(page);
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'Kontör ekle' }).click();
      await expect(page.getByRole('dialog', { name: 'Kontör ekle' })).toBeVisible();
      await settle(page);
    },
  },
  {
    path: `/markalar/${demoBrandId}?sekme=kontor`,
    name: 'PMarkaDetayKontor',
    heading: 'Kuaför Defne',
    act: (page) => expect(page.getByRole('table', { name: 'Kontör hareketleri' })).toBeVisible(),
  },
  // Dilim 13: markayı askıya alma.
  {
    path: `/markalar/${demoBrandId}`,
    name: 'PMarkaDetayAskiyaAl',
    heading: 'Kuaför Defne',
    setup: async (page) => {
      await asAdmin(page);
      await brandStatusDemo(page, 'Active');
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'Askıya al' }).click();
      const dialog = page.getByRole('dialog', { name: 'Markayı askıya al' });
      await dialog.getByRole('radio', { name: /Önceden bildirildi/ }).check();
      await dialog
        .getByLabel('Salona yazılacak not')
        .fill(
          'Kaporası alınan randevuların verilmediğine dair şikâyetler aldık. Görüşmek için bize yazın.',
        );
      await dialog
        .getByLabel('İç neden')
        .fill('Üç müşteri şikâyeti; 18 Kasım’da telefonla uyarıldı.');
      await settle(page);
    },
    viewport: { width: 1440, height: 1080 },
  },
  ...[1440, 1199, 899].map((width) => ({
    path: `/markalar/${demoBrandId}`,
    name: width === 1440 ? 'PMarkaDetayAskida' : `PMarkaDetayAskida${String(width)}`,
    heading: 'Kuaför Defne',
    setup: async (page: Page) => {
      await asAdmin(page);
      await brandStatusDemo(page, 'Suspended');
    },
    act: (page: Page) => expect(page.getByRole('button', { name: 'Yeniden aç' })).toBeEnabled(),
    viewport: { width, height: 1160 },
  })),
  {
    path: `/markalar/${demoBrandId}`,
    name: 'PMarkaDetayYenidenAc',
    heading: 'Kuaför Defne',
    setup: async (page) => {
      await asAdmin(page);
      await brandStatusDemo(page, 'Suspended');
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'Yeniden aç' }).click();
      await page
        .getByRole('dialog', { name: 'Markayı yeniden aç' })
        .getByLabel('İç neden')
        .fill('Kaporalar iade edildi, sahiple telefonda görüşüldü.');
      await settle(page);
    },
    viewport: { width: 1440, height: 1160 },
  },
  // Dilim 12: kurulumu bitmemiş marka ve Etkinlik sekmesi.
  ...[1440, 1199, 899].map((width) => ({
    path: `/markalar/${demoBrandId}`,
    name: width === 1440 ? 'PMarkaDetayKurulum' : `PMarkaDetayKurulum${String(width)}`,
    heading: 'Berber Cem',
    setup: newBrandDemo,
    act: (page: Page) => expect(page.getByText('1/5 tamam')).toBeVisible(),
    viewport: { width, height: 900 },
  })),
  ...[1440, 1199, 899].map((width) => ({
    path: `/markalar/${demoBrandId}?sekme=etkinlik`,
    name: width === 1440 ? 'PMarkaDetayEtkinlik' : `PMarkaDetayEtkinlik${String(width)}`,
    heading: 'Kuaför Defne',
    setup: sessionsDemo,
    act: (page: Page) => expect(page.getByText('son 30 gün · 6 giriş')).toBeVisible(),
    viewport: { width, height: 900 },
  })),
  {
    path: `/markalar/${demoBrandId}?sekme=etkinlik`,
    name: 'PMarkaDetayEtkinlikBos',
    heading: 'Kuaför Defne',
    setup: noSessionsDemo,
    act: (page) =>
      expect(page.getByRole('heading', { name: 'Son 30 günde giriş yok' })).toBeVisible(),
  },
  // Dilim 12: "Dikkat isteyen" süzgeci ve Kullanım sekmesi.
  ...[1440, 1199, 899].map((width) => ({
    path: '/markalar?filtre=NeedsAttention',
    name: width === 1440 ? 'PMarkalarDikkat' : `PMarkalarDikkat${String(width)}`,
    heading: 'Markalar',
    setup: brandsDemo,
    act: async (page: Page) => {
      await expect(page.getByText('Kurulum takıldı')).toBeVisible();
      await expect(page.getByText('Spa Moda')).toHaveCount(0);
    },
    viewport: { width, height: 900 },
  })),
  ...[1440, 1199, 899].map((width) => ({
    path: `/markalar/${demoBrandId}?sekme=kullanim`,
    name: width === 1440 ? 'PMarkaDetayKullanim' : `PMarkaDetayKullanim${String(width)}`,
    heading: 'Nail Studio Moda',
    setup: usageDemo,
    act: (page: Page) => expect(page.getByText("son 30 gün · 96 mesajın 17'si")).toBeVisible(),
    viewport: { width, height: 900 },
  })),
  {
    path: `/markalar/${demoBrandId}?sekme=kullanim`,
    name: 'PMarkaDetayKullanimBos',
    heading: 'Berber Cem',
    setup: emptyUsageDemo,
    act: (page) => expect(page.getByRole('heading', { name: 'Henüz randevu yok' })).toBeVisible(),
  },
  {
    path: '/onay',
    name: 'POnay',
    heading: 'Onay kuyrukları',
    setup: queueDemo,
    act: (page) => expect(page.getByText('Bankada eşleşen hareket var')).toHaveCount(2),
  },
  {
    path: '/onay',
    name: 'POnay1199',
    heading: 'Onay kuyrukları',
    setup: queueDemo,
    act: (page) => expect(page.getByText('Bankada eşleşen hareket var')).toHaveCount(2),
    viewport: { width: 1199, height: 900 },
  },
  {
    path: '/onay?sekme=sms',
    name: 'POnaySms',
    heading: 'Onay kuyrukları',
    setup: queueDemo,
    act: (page) => expect(page.getByText(/NAILSTUDIO · şu an OMVILA/)).toBeVisible(),
  },
  {
    path: '/onay',
    name: 'POnayBos',
    heading: 'Onay kuyrukları',
    setup: emptyQueueDemo,
    act: (page) => expect(page.getByRole('heading', { name: 'Bekleyen onay yok' })).toBeVisible(),
  },
  // R1: kapatma talebi sekmesi (yalnız Yönetici rolü).
  {
    path: '/onay?sekme=kapatma',
    name: 'POnayKapatma',
    heading: 'Onay kuyrukları',
    setup: closureQueueDemo,
    act: (page) => expect(page.getByText('E-posta yok:')).toBeVisible(),
  },
  {
    path: '/onay?sekme=kapatma',
    name: 'POnayKapatmaBos',
    heading: 'Onay kuyrukları',
    setup: (page) => closureQueueDemo(page, false),
    act: (page) =>
      expect(page.getByRole('heading', { name: 'Bekleyen kapatma talebi yok' })).toBeVisible(),
  },
  {
    path: '/onay?sekme=kapatma',
    name: 'POnayKapatmaOnayla',
    heading: 'Onay kuyrukları',
    setup: closureQueueDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Kuaför Defne işletmesini kapat' }).click();
      await expect(page.getByRole('dialog', { name: 'İşletmeyi kapat' })).toBeVisible();
      await settle(page);
    },
  },
  {
    path: '/onay?sekme=kapatma',
    name: 'POnayKapatmaReddet',
    heading: 'Onay kuyrukları',
    setup: closureQueueDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Kuaför Defne kapatma talebini reddet' }).click();
      const dialog = page.getByRole('dialog', { name: 'Kapatma talebini reddet' });
      await dialog.getByLabel('Neden').fill('İşletme sahibi telefonla vazgeçtiğini bildirdi.');
      await settle(page);
    },
  },
  {
    path: `/onay/havale/${defneNoticeId}`,
    name: 'POnayDetay',
    heading: 'Kuaför Defne · havale bildirimi',
    setup: noticeDetailDemo,
    act: (page) => expect(page.getByRole('radio', { name: /DEFNE KAYA/ })).toBeChecked(),
  },
  {
    path: `/onay/havale/${defneNoticeId}`,
    name: 'POnayDetayKontrol',
    heading: 'Kuaför Defne · havale bildirimi',
    setup: noticeDetailDemo,
    act: async (page) => {
      await page.getByRole('radio', { name: /KAAN ÖZTÜRK/ }).check();
      await expect(page.getByText('Kontrol edin:')).toBeVisible();
    },
  },
  {
    path: '/onay/banka-hareketleri',
    name: 'PBankaHareketleri',
    heading: 'Banka hareketleri',
    setup: bankDemo,
    act: (page) => expect(page.getByText('Eşleşti · Spa Moda')).toBeVisible(),
  },
  {
    path: '/abonelikler',
    name: 'PAbonelikler',
    heading: 'Abonelikler',
    setup: subscriptionsDemo,
    act: (page) => expect(page.getByText('Aktif · kontör bitti')).toBeVisible(),
  },
  {
    path: '/denetim',
    name: 'PDenetim',
    heading: 'Denetim kaydı',
    setup: auditDemo,
    act: async (page) => {
      await expect(page.getByText('KVKK silme tamamlandı')).toBeVisible();
      await expect(page.getByRole('button', { name: 'Dışa aktar' })).toBeDisabled();
    },
  },
  {
    path: '/planlar',
    name: 'PPlanlar',
    heading: 'Planlar ve fiyat',
    setup: (page) => plansDemo(page),
    act: async (page) => {
      await expect(page.getByText('241 marka')).toBeVisible();
      await expect(page.getByRole('button', { name: 'Planı düzenle' })).toBeDisabled();
    },
  },
  // T-188: deneme kampanyaları (Yönetici).
  {
    path: '/planlar',
    name: 'PPlanlarKampanyaBos',
    heading: 'Planlar ve fiyat',
    setup: async (page) => {
      await asAdmin(page);
      await plansDemo(page, 'none');
    },
    act: (page) => expect(page.getByText('Kampanya yok')).toBeVisible(),
    viewport: { width: 1440, height: 960 },
  },
  {
    path: '/planlar',
    name: 'PKampanyaEkle',
    heading: 'Planlar ve fiyat',
    setup: async (page) => {
      await asAdmin(page);
      await plansDemo(page, 'none');
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'Kampanya ekle' }).click();
      const dialog = page.getByRole('dialog', { name: 'Kampanya ekle' });
      await dialog.getByLabel('Kampanya adı').fill('Açılış');
      await dialog.getByLabel('Başlangıç').fill('2026-12-26');
      await dialog.getByLabel('Son kayıt günü').fill('2027-01-31');
      await dialog.getByLabel('Deneme süresi (gün)').fill('30');
      await dialog.getByLabel('Deneme hediyesi (SMS)').fill('400');
      await dialog
        .getByLabel('Sitede görünen metin')
        .fill('31 Ocak’a kadar kaydolun, 30 gün ücretsiz kullanın.');
      await settle(page);
    },
    viewport: { width: 1440, height: 960 },
  },
  {
    path: '/planlar',
    name: 'PKampanyaBitir',
    heading: 'Planlar ve fiyat',
    setup: async (page) => {
      await asAdmin(page);
      await plansDemo(page, 'opening');
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'Bitir: Açılış' }).click();
      const dialog = page.getByRole('dialog', { name: 'Kampanyayı bitir' });
      await expect(dialog.getByText(/18 markanın hakkı değişmez/)).toBeVisible();
      await settle(page);
    },
  },
  // T-183: uygulama sürümleri (Yönetici; tasarımdaki gibi Düzenle açık).
  {
    path: '/surumler',
    name: 'PSurumler',
    heading: 'Uygulama sürümleri',
    setup: async (page) => {
      await asAdmin(page);
      await appVersionsDemo(page);
    },
    act: (page) => expect(page.getByText('Ayşe Demir · 19 Ara 10:05').first()).toBeVisible(),
  },
  {
    path: '/surumler',
    name: 'PSurumDuzenle',
    heading: 'Uygulama sürümleri',
    setup: async (page) => {
      await asAdmin(page);
      await appVersionsDemo(page);
    },
    act: async (page) => {
      await page.getByRole('button', { name: 'Düzenle: OMVILA İşletme iOS' }).click();
      const dialog = page.getByRole('dialog', { name: 'Sürüm kuralını düzenle' });
      await dialog.getByLabel('En düşük sürüm').fill('1.1.0');
      await expect(dialog.getByText(/37 cihaz güncellemeden/)).toBeVisible();
      await dialog.getByRole('checkbox').check();
      await page.mouse.move(0, 0);
      await settle(page);
    },
  },
  // T-129: kenar menüdeki kullanıcı satırından açılan profil menüsü (kimlik, tema, "Oturumu kapat").
  {
    path: '/',
    name: 'ProfilMenu',
    heading: 'Platform',
    setup: overviewDemo,
    act: async (page) => {
      await page.getByRole('button', { name: 'Profil menüsü' }).click();
      const menu = page.getByRole('menu', { name: 'Profil menüsü' });
      await expect(menu.getByRole('menuitem', { name: 'Oturumu kapat' })).toBeVisible();
      await settle(page);
    },
  },
];

/** Pencerenin açılış hareketi bitsin. */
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
      await expect(
        page.getByRole('heading', { level: 1, name: screen.heading, exact: true }),
      ).toBeVisible();
      await screen.act?.(page);
      await page.screenshot({
        path: `e2e-results/ekranlar/${screen.name}${theme === 'dark' ? 'Koyu' : ''}.png`,
        fullPage: true,
      });
      expect(errors).toEqual([]);
    });
  }
}

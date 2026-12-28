import { expect, test } from '@playwright/test';

// Görsel karşılaştırma (test-stratejisi.md): sayfaların açık/koyu, masaüstü (1440 px)/mobil (390 px) görüntüleri
// e2e-results/ekranlar altına yazılır; design/ekranlar/tanitim-sitesi ile yan yana insan gözüyle karşılaştırılır.
// Otomatik piksel karşılaştırması yok. Dosya adları tasarımla aynı: Main, MainKoyu, MainMobil, MainMobilKoyu…
const pages = [
  { name: 'Main', path: '/', heading: 'Saatiniz boş kalmasın' },
  { name: 'Kapora', path: '/kapora/', heading: 'Kapora sizin hesabınıza, komisyonsuz' },
  { name: 'Kuafor', path: '/kuafor/', heading: 'Kuaförler için online randevu' },
  { name: 'Berber', path: '/berber/', heading: 'Berberler için online randevu' },
  {
    name: 'GuzellikMerkezi',
    path: '/guzellik-merkezi/',
    heading: 'Güzellik salonları için online randevu',
  },
  { name: 'SpaMasaj', path: '/spa-masaj/', heading: 'Spa ve masaj salonları için online randevu' },
  { name: 'Diyetisyen', path: '/diyetisyen/', heading: 'Diyetisyenler için online randevu' },
  {
    name: 'DovmePiercing',
    path: '/dovme-piercing/',
    heading: 'Dövme ve piercing stüdyoları için online randevu',
  },
  { name: 'PetKuaforu', path: '/pet-kuaforu/', heading: 'Pet kuaförleri için online randevu' },
  {
    name: 'KisiselAntrenor',
    path: '/kisisel-antrenor/',
    heading: 'Kişisel antrenörler için online randevu',
  },
  { name: 'OzelDers', path: '/ozel-ders/', heading: 'Özel ders verenler için online randevu' },
  {
    name: 'FotografStudyosu',
    path: '/fotograf-studyosu/',
    heading: 'Fotoğraf stüdyoları için online randevu',
  },
  {
    name: 'Danismanlik',
    path: '/danismanlik/',
    heading: 'Danışmanlar ve koçlar için online randevu',
  },
  { name: 'Fiyatlar', path: '/fiyatlar/', heading: 'İşletmenize göre plan' },
  { name: 'Rehber', path: '/rehber/', heading: 'Randevuyla çalışanlar için rehber' },
  {
    name: 'RehberMesaj',
    path: '/rehber/randevu-mesaji-ornekleri/',
    heading: 'Randevu mesajı örnekleri: onay, hatırlatma, iptal',
  },
  {
    name: 'RehberKapora',
    path: '/rehber/kuafor-kapora-iadesi/',
    heading: 'Kuaförde kapora: nasıl istenir, iade edilir mi?',
  },
  {
    name: 'RehberDefter',
    path: '/rehber/randevu-defteri-excel/',
    heading: 'Randevu defteri: Excel şablonu ve doğru kullanımı',
  },
  {
    name: 'RehberTakip',
    path: '/rehber/musteri-takip-formu/',
    heading: 'Müşteri ve seans takip formu: Excel ve çıktı',
  },
  {
    name: 'RehberFiyat',
    path: '/rehber/kuafor-fiyat-listesi/',
    heading: 'Kuaför fiyat listesi: şablon ve doğru yazım',
  },
  {
    name: 'RehberGelmeyen',
    path: '/rehber/randevuya-gelmeyen-musteri/',
    heading: 'Randevuya gelmeyen müşteri nasıl azaltılır?',
  },
  {
    name: 'RehberKuaforAcmak',
    path: '/rehber/kuafor-salonu-acmak/',
    heading: 'Kuaför ve berber salonu nasıl açılır?',
  },
  {
    name: 'RehberGuzellikAcmak',
    path: '/rehber/guzellik-salonu-acmak/',
    heading: 'Güzellik salonu açmak: şartlar ve yasak işlemler',
  },
  {
    name: 'RehberPaketIptal',
    path: '/rehber/paket-iptali-iade/',
    heading: 'Müşteri paketi iptal ederse iade nasıl hesaplanır?',
  },
  {
    name: 'RehberIys',
    path: '/rehber/kampanya-mesaji-iys/',
    heading: 'Kampanya mesajı ve İYS: salonlar için kurallar',
  },
  { name: 'Yakinda', path: '/yakinda/', heading: 'Saatiniz boş kalmasın' },
  { name: 'Kvkk', path: '/yasal/kvkk/', heading: 'KVKK aydınlatma metni' },
  { name: 'KullanimKosullari', path: '/yasal/kullanim-kosullari/', heading: 'Kullanım koşulları' },
  { name: 'Iletisim', path: '/yasal/iletisim/', heading: 'İletişim' },
  { name: 'HesapSilme', path: '/yasal/hesap-silme/', heading: 'Hesap silme' },
  { name: 'VeriIslemeEki', path: '/yasal/veri-isleme-eki/', heading: 'Veri işleme eki' },
] as const;

for (const mobile of [false, true]) {
  for (const theme of ['light', 'dark'] as const) {
    for (const page of pages) {
      const name = `${page.name}${mobile ? 'Mobil' : ''}${theme === 'dark' ? 'Koyu' : ''}`;
      test(name, async ({ page: tab }) => {
        const errors: string[] = [];
        tab.on('pageerror', (error) => errors.push(error.message));
        if (mobile) await tab.setViewportSize({ width: 390, height: 844 });
        // Kaydırınca belirme tam sayfa görüntüsünde bölümleri gizlemesin (Motion.tsx hareket azaltılınca gizlemez).
        await tab.emulateMedia({ colorScheme: theme, reducedMotion: 'reduce' });
        await tab.goto(page.path);
        await expect(tab.getByRole('heading', { level: 1, name: page.heading })).toBeVisible();
        await expect(tab.locator('html')).toHaveAttribute('data-theme', theme);
        // Tembel yüklenen görseller tam sayfa görüntüsüne girsin.
        for (const img of await tab.locator('img:visible').all()) {
          await img.scrollIntoViewIfNeeded();
          await expect(img).toHaveJSProperty('complete', true);
        }
        // Yapışkan üst menü ve bölüm listesi tam sayfa görüntüsünde kaydırılan yerde kalmasın.
        await tab.evaluate(() => {
          window.scrollTo(0, 0);
        });
        await tab.screenshot({
          path: `e2e-results/ekranlar/${name}.png`,
          fullPage: true,
          animations: 'disabled',
        });
        expect(errors).toEqual([]);
      });
    }
  }
}

// T-129: üst bardaki tema düğmesi ve menüsü (Açık · Koyu · Sistem). Sistem tercihiyle açılır; görüntü üst bölümdür.
for (const theme of ['light', 'dark'] as const) {
  test(`TemaMenu${theme === 'dark' ? 'Koyu' : ''}`, async ({ page: tab }) => {
    await tab.emulateMedia({ colorScheme: theme });
    await tab.goto('/');
    await tab.getByRole('button', { name: 'Tema: Sistem' }).click();
    const menu = tab.getByRole('menu', { name: 'Tema' });
    await expect(menu.getByRole('menuitemradio', { name: 'Sistem' })).toHaveAttribute(
      'aria-checked',
      'true',
    );
    await expect(menu.getByText('Sistem, cihazınızın ayarını izler.')).toBeVisible();
    await tab.screenshot({
      path: `e2e-results/ekranlar/TemaMenu${theme === 'dark' ? 'Koyu' : ''}.png`,
      animations: 'disabled',
    });
  });
}

// T-188: deneme kampanyası sürerken ana sayfa (MainKampanya). API Playwright'ta karşılanır.
for (const mobile of [false, true]) {
  for (const theme of ['light', 'dark'] as const) {
    const name = `MainKampanya${mobile ? 'Mobil' : ''}${theme === 'dark' ? 'Koyu' : ''}`;
    test(name, async ({ page: tab }) => {
      const siteText = '31 Ocak’a kadar kaydolun, 30 gün ücretsiz kullanın.';
      await tab.route('**/api/v1/public/trial-offer', (route) =>
        route.fulfill({
          headers: { 'access-control-allow-origin': '*', 'access-control-allow-headers': '*' },
          json: { trialDays: 30, trialCredits: 400, campaign: { siteText, endsOn: '2027-01-31' } },
        }),
      );
      if (mobile) await tab.setViewportSize({ width: 390, height: 844 });
      await tab.emulateMedia({ colorScheme: theme, reducedMotion: 'reduce' });
      await tab.goto('/');
      await expect(tab.getByText(siteText)).toBeVisible();
      await expect(tab.getByRole('heading', { name: '30 gün ücretsiz deneyin' })).toBeVisible();
      await expect(tab.getByText(/Denemede 400 SMS kontörü hediye\./)).toBeVisible();
      for (const img of await tab.locator('img:visible').all()) {
        await img.scrollIntoViewIfNeeded();
        await expect(img).toHaveJSProperty('complete', true);
      }
      await tab.evaluate(() => {
        window.scrollTo(0, 0);
      });
      await tab.screenshot({
        path: `e2e-results/ekranlar/${name}.png`,
        fullPage: true,
        animations: 'disabled',
      });
    });
  }
}

// T-153: "Haber al" sonrası (YakindaTamam). API Playwright'ta karşılanır (CORS başlıklarıyla; ön uçuş dahil).
for (const mobile of [false, true]) {
  for (const theme of ['light', 'dark'] as const) {
    const name = `YakindaTamam${mobile ? 'Mobil' : ''}${theme === 'dark' ? 'Koyu' : ''}`;
    test(name, async ({ page: tab }) => {
      const bodies: unknown[] = [];
      await tab.route('**/api/v1/public/launch-notifications', async (route) => {
        if (route.request().method() === 'POST') bodies.push(route.request().postDataJSON());
        await route.fulfill({
          status: 204,
          headers: {
            'access-control-allow-origin': '*',
            'access-control-allow-headers': '*',
            'access-control-allow-methods': 'POST',
          },
        });
      });
      if (mobile) await tab.setViewportSize({ width: 390, height: 844 });
      await tab.emulateMedia({ colorScheme: theme, reducedMotion: 'reduce' });
      await tab.goto('/yakinda/');
      await tab.getByLabel('E-posta adresiniz').fill('defne@ornek.com');
      await tab.getByRole('checkbox').check();
      await tab.getByRole('button', { name: 'Haber al' }).click();
      await expect(tab.getByText('Kaydınız alındı')).toBeVisible();
      expect(bodies).toEqual([
        { email: 'defne@ornek.com', consent: true, consentVersion: '2026-12-19' },
      ]);
      for (const img of await tab.locator('img:visible').all()) {
        await img.scrollIntoViewIfNeeded();
        await expect(img).toHaveJSProperty('complete', true);
      }
      // Tam sayfa çekimi görünüm alanını yeniden boyutlandırır ve gizli telefon görselinin giriş animasyonu baştan
      // başlar. Görünüm alanı önce sayfa boyuna getirilir, animasyonlar bitince çekilir.
      const height = await tab.evaluate(() => document.documentElement.scrollHeight);
      await tab.setViewportSize({ width: mobile ? 390 : 1440, height });
      await tab.waitForFunction(() =>
        Array.from(document.querySelectorAll('[data-enter]')).every((el) =>
          el.getAnimations().every((animation) => animation.playState === 'finished'),
        ),
      );
      await tab.screenshot({ path: `e2e-results/ekranlar/${name}.png`, animations: 'disabled' });
    });
  }
}

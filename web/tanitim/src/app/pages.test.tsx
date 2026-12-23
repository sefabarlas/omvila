import type { ReactElement } from 'react';
import { fireEvent, render, screen, within } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import pricingJson from '@content/pricing.json';
import { SiteFooter } from '@/components/SiteFooter';
import { SiteHeader } from '@/components/SiteHeader';
import RootLayout from './layout';

vi.mock('next/navigation', () => ({ notFound: vi.fn() }));

async function renderPage(path: 'home' | 'pricing') {
  vi.stubEnv('NEXT_PUBLIC_PANEL_URL', 'https://salon.example.test');
  const module =
    path === 'home' ? await import('./(site)/page') : await import('./(site)/fiyatlar/page');
  const Page = module.default;
  // <html> jsdom'da body'ye çizilemez; düzenin gövdesi (başlık, alt bilgi) ayrıca sınanır.
  return render(<Page />);
}

function byId(id: string): HTMLElement {
  const element = document.getElementById(id);
  if (!element) throw new Error(`#${id} yok`);
  return element;
}

const bracketPlaceholder = /\[[A-ZÇĞİÖŞÜ ]+\]/;
const narrowing = /kuaför|berber|güzellik|salonlar için/i;

describe('ana sayfa', () => {
  it("hero, deneme süresi pricing.json'dan ve kayıt bağlantısı", async () => {
    await renderPage('home');
    expect(screen.getByRole('heading', { level: 1, name: 'Saatiniz boş kalmasın' })).toBeTruthy();
    expect(
      screen.getByText(
        `${String(pricingJson.trialDays)} gün ücretsiz · Kart gerekmez · Telefonla giriş`,
      ),
    ).toBeTruthy();
    for (const link of screen.getAllByRole('link', { name: /Ücretsiz dene/ })) {
      expect(link.getAttribute('href')).toBe('https://salon.example.test/kayit');
    }
  });

  it("üç dert kartı, kapora adımları ve veri bölümü; süreler site.json'dan", async () => {
    await renderPage('home');
    const cards = within(byId('ozellikler')).getAllByRole('heading', { level: 3 });
    expect(cards.map((card) => card.textContent)).toEqual([
      'Hatırlatma kendiliğinden gider',
      'Daha önce gelmeyenden kapora istenir',
      'Boşalan saat bekleyene teklif edilir',
    ]);
    expect(
      screen.getByText(/Randevudan bir gün ve iki saat önce müşteriye SMS gider/),
    ).toBeTruthy();
    expect(screen.getByText(/15 dakika onun için tutulur/)).toBeTruthy();
    const deposit = byId('nasil-calisir');
    expect(within(deposit).getAllByRole('heading', { level: 3 })).toHaveLength(4);
    expect(
      within(deposit).getByText(/OMVILA ödemeye aracılık etmez, komisyon almaz\./),
    ).toBeTruthy();
    expect(screen.getByRole('heading', { name: 'Müşterileriniz size aittir' })).toBeTruthy();
  });

  it("fiyat özeti ve deneme kontörü pricing.json'dan", async () => {
    await renderPage('home');
    expect(
      screen.getByRole('heading', { name: /^Aylık 549\s₺’den başlayan planlar$/ }),
    ).toBeTruthy();
    expect(screen.getByText('KDV hariç · Yıllık ödemede 2 ay hediye')).toBeTruthy();
    expect(screen.getByText(/Denemede 200 SMS kontörü hediye/)).toBeTruthy();
  });

  it('sektöre daraltan, yer tutucu veya ödeme alan ifade yok', async () => {
    const { container } = await renderPage('home');
    const text = container.textContent;
    expect(text).not.toMatch(narrowing);
    expect(text).not.toMatch(bracketPlaceholder);
    expect(text).not.toMatch(/WhatsApp|yakında/i);
  });
});

describe('fiyatlar', () => {
  it("üç plan, önerilen rozeti, fiyatlar ve sınırlar pricing.json'dan (S-14)", async () => {
    await renderPage('pricing');
    const plans = screen.getByRole('region', { name: 'Planlar' });
    const names = within(plans).getAllByRole('heading', { level: 2 });
    expect(names.map((name) => name.textContent)).toEqual(['Tekil', 'Salon', 'Salon Plus']);
    expect(within(plans).getAllByText('Önerilen')).toHaveLength(1);
    for (const price of ['549 ₺', '1.290 ₺', '2.490 ₺']) {
      expect(within(plans).getByText(price)).toBeTruthy();
    }
    expect(within(plans).getAllByText('KDV hariç')).toHaveLength(3);
    expect(within(plans).getByText('KDV dahil 658,80 ₺')).toBeTruthy();
    expect(within(plans).getByText('10 personele kadar')).toBeTruthy();
    expect(within(plans).getByText(/^2 şube dahil, ek şube 990\s₺\/ay$/)).toBeTruthy();
    expect(within(plans).queryByText(/yakında açıklanacak|Öncelikli destek/)).toBeNull();
  });

  it('Yıllık seçilince 10 ay bedeli ve KDV dahil yıllık tutar', async () => {
    await renderPage('pricing');
    fireEvent.click(screen.getByRole('button', { name: /^Yıllık/ }));
    const plans = screen.getByRole('region', { name: 'Planlar' });
    expect(within(plans).getByText('12.900 ₺')).toBeTruthy();
    expect(within(plans).getAllByText('/yıl')).toHaveLength(3);
    expect(within(plans).getByText('KDV dahil 15.480 ₺')).toBeTruthy();
  });

  it('SMS hesaplayıcısı: 300 randevu 900 SMS, kapora açılınca artar', async () => {
    await renderPage('pricing');
    expect(screen.getByText('900 SMS')).toBeTruthy();
    expect(screen.getByText('1.000’lik paket yeterli')).toBeTruthy();
    fireEvent.click(screen.getByRole('button', { name: 'Kapora isteniyor' }));
    expect(screen.getByText('960 SMS')).toBeTruthy();
    fireEvent.change(screen.getByLabelText('Aylık randevu sayısı'), { target: { value: '1000' } });
    expect(screen.getByText('3.200 SMS')).toBeTruthy();
  });

  it("kontör paketleri, KDV dahil tutar ve karakter sınırı pricing.json'dan", async () => {
    await renderPage('pricing');
    const table = screen.getByRole('table', { name: 'Kontör paketleri' });
    for (const label of ['1.000 kontör', '5.000 kontör', '20.000 kontör']) {
      expect(within(table).getByText(label)).toBeTruthy();
    }
    expect(within(table).getByText('418,80 ₺')).toBeTruthy();
    expect(
      screen.getAllByText(/155 karaktere kadar bir mesaj bir kontördür/).length,
    ).toBeGreaterThan(0);
  });

  it('karşılaştırma: her özellik bütün planlarda, şube ve personel sınırı farklı', async () => {
    await renderPage('pricing');
    const table = screen.getByRole('table', { name: '' });
    expect(within(table).getByRole('rowheader', { name: 'Kapıda sıra' })).toBeTruthy();
    expect(within(table).getByText('10’a kadar')).toBeTruthy();
    expect(within(table).getAllByText('Tek şube')).toHaveLength(2);
  });

  it('SSS: dokuz soru, ilki açık; kartla ödeme anılmaz', async () => {
    const { container } = await renderPage('pricing');
    const faq = byId('sss');
    expect(within(faq).getAllByRole('heading', { level: 3 })).toHaveLength(9);
    expect(
      within(faq).getByText(/^Plan seçip havaleyle ödersiniz\. Ödeme yapılmazsa 7 gün/),
    ).toBeTruthy();
    expect(within(faq).getByText(/Salon Plus’ta 2 şube dahildir/)).toBeTruthy();
    expect(container.textContent).not.toMatch(bracketPlaceholder);
    expect(container.textContent).not.toMatch(/salonlar|kuaför/i);
  });
});

describe('düzen', () => {
  it('lang="tr", menü ve yasal bağlantılar', () => {
    vi.stubEnv('NEXT_PUBLIC_PANEL_URL', 'https://salon.example.test');
    expect((RootLayout({ children: null }) as ReactElement<{ lang: string }>).props.lang).toBe(
      'tr',
    );
    render(
      <>
        <SiteHeader />
        <SiteFooter />
      </>,
    );
    const menu = screen.getByRole('navigation', { name: 'Ana menü' });
    expect(
      within(menu)
        .getAllByRole('link')
        .map((link) => link.textContent),
    ).toEqual(['Özellikler', 'Nasıl çalışır', 'Kapora', 'Fiyatlar', 'Sık sorulanlar']);
    expect(
      screen.getByRole('banner').querySelector('a[href$="/giris"]')?.getAttribute('href'),
    ).toBe('https://salon.example.test/giris');
    const footer = screen.getByRole('contentinfo');
    // Sondaki eğik çizgiyi Next derlemede ekler (trailingSlash); testte Link onu atar.
    expect(
      within(footer).getByRole('link', { name: 'KVKK aydınlatma metni' }).getAttribute('href'),
    ).toMatch(/^\/yasal\/kvkk\/?$/);
    expect(within(footer).getByRole('link', { name: 'Hesap silme' }).getAttribute('href')).toMatch(
      /^\/yasal\/hesap-silme\/?$/,
    );
    expect(
      within(footer).getByRole('link', { name: 'Veri işleme eki' }).getAttribute('href'),
    ).toMatch(/^\/yasal\/veri-isleme-eki\/?$/);
    expect(
      within(footer)
        .getAllByRole('link')
        .slice(-5)
        .map((link) => link.textContent),
    ).toEqual([
      'KVKK aydınlatma metni',
      'Kullanım koşulları',
      'Veri işleme eki',
      'Hesap silme',
      'İletişim',
    ]);
  });
});

describe('tema (TemaMenu)', () => {
  it('üst bar menüsü: Açık · Koyu · Sistem; seçim saklanır ve uygulanır, alt bilgi seçici eşlenir', () => {
    localStorage.removeItem('omvila.tema');
    render(
      <>
        <SiteHeader />
        <SiteFooter />
      </>,
    );
    const trigger = screen.getByRole('button', { name: 'Tema: Sistem' });
    expect(trigger.getAttribute('aria-haspopup')).toBe('menu');
    fireEvent.click(trigger);
    const menu = screen.getByRole('menu', { name: 'Tema' });
    expect(
      within(menu)
        .getAllByRole('menuitemradio')
        .map((o) => [o.textContent, o.getAttribute('aria-checked')]),
    ).toEqual([
      ['Açık', 'false'],
      ['Koyu', 'false'],
      ['Sistem', 'true'],
    ]);
    expect(within(menu).getByText('Sistem, cihazınızın ayarını izler.')).toBeTruthy();
    fireEvent.click(within(menu).getByRole('menuitemradio', { name: 'Koyu' }));
    expect(document.documentElement.dataset.theme).toBe('dark');
    expect(localStorage.getItem('omvila.tema')).toBe('dark');
    const footerGroup = screen.getByRole('group', { name: 'Tema' });
    expect(
      within(footerGroup).getByRole('button', { name: 'Koyu' }).getAttribute('aria-pressed'),
    ).toBe('true');

    fireEvent.keyDown(document, { key: 'Escape' });
    expect(screen.queryByRole('menu')).toBeNull();
    expect(document.activeElement).toBe(screen.getByRole('button', { name: 'Tema: Koyu' }));

    fireEvent.click(within(footerGroup).getByRole('button', { name: 'Sistem' }));
    expect(localStorage.getItem('omvila.tema')).toBeNull();
    expect(document.documentElement.dataset.theme).toBe('light');
  });
});

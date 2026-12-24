import { render, screen, within } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { pricing } from '@/lib/pricing';
import { site } from '@/lib/site';
import { terms } from '@/lib/terms';
import TermsPage from './page';

// Kural: kullanım koşulları (KullanimKosullari.png). Ürün kuralları bağlayıcı: OMVILA ödeme almaz, kapora salonun IBAN'ına
// havaledir; salon keşfi yoktur; randevu verisinde veri sorumlusu salondur (urun-kurallari.md, H-02, H-05). Elle eklenen
// müşteriyi WhatsApp/SMS ve Meta aktarımı konusunda bilgilendirmek salonun yükümlülüğüdür; veri işleme eki koşulların
// parçasıdır (H-07, KARAR-GUNLUGU § WhatsApp hukuk kararları K1, K3).
class NoopObserver {
  observe = vi.fn();
  disconnect = vi.fn();
}

describe('Kullanım koşulları', () => {
  afterEach(() => {
    vi.unstubAllEnvs();
    vi.unstubAllGlobals();
  });

  function renderPage() {
    vi.stubGlobal('IntersectionObserver', NoopObserver);
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_AD', 'Deniz Örnek');
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_ADRES', 'Örnek Sokak No 2, Ankara');
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA', 'basvuru@ornek.test');
    return render(<TermsPage />);
  }

  it('başlık, sürüm ve bölümler; bölüm listesi', () => {
    renderPage();
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Kullanım koşulları');
    expect(screen.getByText('Sürüm: 24 Aralık 2026')).toBeTruthy();
    // Kural: T-188 — ilan edilen kampanya süresi standart denemenin önüne geçer.
    expect(
      screen.getByText(
        /Kayıt olduğunuz gün daha uzun süreli bir deneme kampanyası ilan edilmişse o süre geçerlidir\./,
      ),
    ).toBeTruthy();
    const titles = screen.getAllByRole('heading', { level: 2 }).map((h) => h.textContent);
    expect(titles).toEqual(terms.sections.map((s) => s.title));
    expect(titles).toContain('Ödemeler ve kapora');
    expect(titles).toContain('Müşteri verileri ve KVKK');
    const contents = screen.getByRole('navigation', { name: 'Bu sayfada' });
    expect(within(contents).getAllByRole('link')).toHaveLength(terms.sections.length);
  });

  it('hizmet sağlayıcı ortamdan; e-posta ve site içi bağlantılar', () => {
    renderPage();
    expect(document.getElementById('taraflar')?.textContent).toContain(
      'Deniz Örnek (Örnek Sokak No 2, Ankara)',
    );
    expect(screen.getByRole('link', { name: 'basvuru@ornek.test' }).getAttribute('href')).toBe(
      'mailto:basvuru@ornek.test',
    );
    expect(screen.getByRole('link', { name: 'Fiyatlar' }).getAttribute('href')).toMatch(
      /^\/fiyatlar\/?$/,
    );
    const section = document.getElementById('iletisim');
    if (!section) throw new Error('İletişim bölümü yok');
    const contact = within(section);
    expect(contact.getByRole('link', { name: 'İletişim' }).getAttribute('href')).toMatch(
      /^\/yasal\/iletisim\/?$/,
    );
    expect(document.body.textContent).not.toMatch(/\{[A-Z_]+\}|\]\(/);
  });

  it('süreler ayardan: deneme, gecikme ve salt okunurdan iptal', () => {
    renderPage();
    const text = document.getElementById('abonelik')?.textContent ?? '';
    expect(text).toContain(`${String(pricing.trialDays)} günlük ücretsiz deneme`);
    expect(text).toContain(`${String(pricing.pastDueGraceDays)} gün içinde ödeme yapılmazsa`);
    expect(text).toContain(`${String(site.readOnlyToCancelledDays)} gün içinde ödenmezse`);
  });

  it('ürün kuralları: ödeme alınmaz, kapora IBAN havalesi, keşif yok, salon veri sorumlusu', () => {
    renderPage();
    const payments = document.getElementById('odemeler')?.textContent ?? '';
    expect(payments).toContain('OMVILA müşterilerden ödeme almaz');
    expect(payments).toContain('IBAN');
    expect(payments).toContain('İadeyi işletme yapar');
    expect(document.getElementById('hizmet')?.textContent).toContain(
      'OMVILA işletmeleri listelemez, aramaz veya önermez',
    );
    expect(document.getElementById('veriler')?.textContent).toContain('veri sorumlusu işletmedir');
  });

  it('salonun bilgilendirme yükümlülüğü ve veri işleme eki (K1, K3)', () => {
    renderPage();
    const data = document.getElementById('veriler');
    if (!data) throw new Error('Müşteri verileri bölümü yok');
    expect(data.textContent).toContain(
      "Müşteriyi panelden veya OMVILA İşletme'den kendiniz eklediğinizde",
    );
    expect(data.textContent).toContain("yurt dışındaki Meta'ya aktarılacağını");
    expect(data.textContent).toContain("WhatsApp yerine SMS'i seçebileceğini");
    expect(data.textContent).toContain('sizin yükümlülüğünüzdür');
    expect(
      within(data).getByRole('link', { name: 'Veri işleme ekinde' }).getAttribute('href'),
    ).toMatch(/^\/yasal\/veri-isleme-eki\/?$/);
    expect(document.getElementById('isletme-hesabi')?.textContent).toContain(
      'WhatsApp veya SMS ile gelen doğrulama koduyla',
    );
    // WhatsApp yalnız işlem bildirimi: şablonla, kampanyasız (ürün kuralı 3, K2).
    expect(document.getElementById('mesajlar')?.textContent).toContain('kampanya içermez');
  });

  it('söz verme sınırları ve ses tonu', () => {
    const all = JSON.stringify(terms);
    // Kartla abonelik T-06'ya kadar anılmaz; keşif "yakında" bile denmez; "Kurum'a bildirildi" denmez (K1 (c)).
    expect(all).not.toMatch(/kredi kart|kartla öde|yakındaki|yakında|bildirildi|KVKK uyumlu/i);
    expect(all).not.toMatch(/lütfen|başarıyla|kolayca|sadece|!/i);
    expect(all).not.toMatch(/\[[A-ZÇĞİÖŞÜ ]+\]/);
  });
});

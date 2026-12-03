import { render, screen, within } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { pricing } from '@/lib/pricing';
import { site } from '@/lib/site';
import { terms } from '@/lib/terms';
import TermsPage from './page';

// Kural: kullanım koşulları (KullanimKosullari.png). Ürün kuralları bağlayıcı: OMVILA ödeme almaz, kapora salonun IBAN'ına
// havaledir; salon keşfi yoktur; randevu verisinde veri sorumlusu salondur (urun-kurallari.md, H-02, H-05).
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
    expect(screen.getByText('Sürüm: 3 Aralık 2026')).toBeTruthy();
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

  it('söz verme sınırları ve ses tonu', () => {
    const all = JSON.stringify(terms);
    // Kartla abonelik T-06'ya kadar anılmaz; WhatsApp yok; keşif "yakında" bile denmez.
    expect(all).not.toMatch(/kredi kart|kartla öde|whatsapp|yakındaki|yakında/i);
    expect(all).not.toMatch(/lütfen|başarıyla|kolayca|sadece|!/i);
    expect(all).not.toMatch(/\[[A-ZÇĞİÖŞÜ ]+\]/);
  });
});

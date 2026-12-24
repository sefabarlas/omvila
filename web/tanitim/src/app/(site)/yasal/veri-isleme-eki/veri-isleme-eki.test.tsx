import { render, screen, within } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { dataProcessing } from '@/lib/data-processing';
import { site } from '@/lib/site';
import { terms } from '@/lib/terms';
import DataProcessingPage from './page';

// Kural: veri işleme eki (VeriIslemeEki.png; H-07, KARAR-GUNLUGU § WhatsApp hukuk kararları K1, K3). Salon veri sorumlusu,
// OMVILA veri işleyen; alt işleyenler ve ülkeleri sayılır; Meta aktarımı standart sözleşme hükümlerine dayanır ama
// "Kurum'a bildirildi" veya "KVKK uyumlu" denmez (K1 (c)); ihlal salona en geç 48 saatte bildirilir (ürün sahibi kararı).
class NoopObserver {
  observe = vi.fn();
  disconnect = vi.fn();
}

describe('Veri işleme eki', () => {
  afterEach(() => {
    vi.unstubAllEnvs();
    vi.unstubAllGlobals();
  });

  function renderPage() {
    vi.stubGlobal('IntersectionObserver', NoopObserver);
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_AD', 'Deniz Örnek');
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_ADRES', 'Örnek Sokak No 2, Ankara');
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA', 'basvuru@ornek.test');
    return render(<DataProcessingPage />);
  }

  function section(id: string): HTMLElement {
    const element = document.getElementById(id);
    if (!element) throw new Error(`${id} bölümü yok`);
    return element;
  }

  function sectionText(id: string): string {
    return section(id).textContent;
  }

  it('başlık, sürüm, bölümler ve bölüm listesi; sürüm kullanım koşullarıyla aynı', () => {
    renderPage();
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Veri işleme eki');
    expect(screen.getByText('Sürüm: 24 Aralık 2026')).toBeTruthy();
    expect(dataProcessing.version).toBe(terms.version);
    const titles = screen.getAllByRole('heading', { level: 2 }).map((h) => h.textContent);
    expect(titles).toEqual(dataProcessing.sections.map((s) => s.title));
    const contents = screen.getByRole('navigation', { name: 'Bu sayfada' });
    expect(within(contents).getAllByRole('link')).toHaveLength(dataProcessing.sections.length);
  });

  it('roller: salon veri sorumlusu, OMVILA veri işleyen; hizmet sağlayıcı ortamdan', () => {
    renderPage();
    const parties = sectionText('taraflar');
    expect(parties).toContain('Deniz Örnek (Örnek Sokak No 2, Ankara)');
    expect(parties).toContain('Salon, müşterilerine ait kişisel verilerin veri sorumlusudur');
    expect(parties).toContain('veri işleyen');
    expect(
      within(section('taraflar'))
        .getByRole('link', { name: 'kullanım koşullarının' })
        .getAttribute('href'),
    ).toMatch(/^\/yasal\/kullanim-kosullari\/?$/);
    expect(screen.getByRole('link', { name: 'basvuru@ornek.test' }).getAttribute('href')).toBe(
      'mailto:basvuru@ornek.test',
    );
    expect(document.body.textContent).not.toMatch(/\{[A-Z_]+\}|\]\(/);
  });

  it('alt işleyenler ve ülkeleri tabloda', () => {
    renderPage();
    const table = within(section('alt-isleyenler')).getByRole('table');
    const names = within(table)
      .getAllByRole('row')
      .slice(1)
      .map((row) => row.querySelector('th')?.textContent);
    expect(names).toEqual([
      'Burtinet',
      'sunucu.com.tr',
      'Mutlucell',
      'Verimor',
      'Meta Platforms (WhatsApp LLC)',
      "Google (Firebase Cloud Messaging; iOS'ta Apple üzerinden)",
      'Google (Google Takvim)',
      'Zoho',
    ]);
    expect(table.textContent).toContain('ABD ve hizmet verdiği diğer ülkeler');
    expect(sectionText('alt-isleyenler')).toContain('en az 15 gün önce');
  });

  it('yurt dışı aktarım: standart sözleşme, SMS seçeneği; bildirim veya uyum iddiası yok (K1 (c))', () => {
    renderPage();
    const transfer = sectionText('yurt-disi');
    expect(transfer).toContain('standart sözleşme hükümleri');
    expect(transfer).toContain('aktaran taraf OMVILA');
    expect(transfer).toContain("SMS'i seçerse");
    expect(JSON.stringify(dataProcessing)).not.toMatch(/bildirildi|KVKK uyumlu|SS-2|SS-3/i);
  });

  it('salonun bilgilendirme yükümlülüğü, ihlal 48 saat, sona erince dışa aktarma süresi ayardan', () => {
    renderPage();
    expect(sectionText('salon')).toContain(
      "Salon müşteriyi panelden veya OMVILA İşletme'den kendisi eklediğinde",
    );
    const breach = sectionText('basvurular');
    expect(breach).toContain('en geç 48 saat içinde salona e-postayla bildiririz');
    expect(breach).toContain('72 saat');
    expect(sectionText('sona-erme')).toContain(
      `${String(site.cancelledArchiveDays)} gün görünür ve panelden dışa aktarılabilir`,
    );
  });

  it('ses tonu ve ürün kuralları: sağlık verisi ve kart bilgisi işlenmez', () => {
    renderPage();
    const all = JSON.stringify(dataProcessing);
    expect(all).not.toMatch(/lütfen|başarıyla|kolayca|sadece|!/i);
    expect(all).not.toMatch(/\[[A-ZÇĞİÖŞÜ ]+\]/);
    const data = sectionText('veriler');
    expect(data).toContain('Sağlık verisi ve diğer özel nitelikli kişisel veriler işlenmez');
    expect(data).toContain('kart bilgisi yok');
  });
});

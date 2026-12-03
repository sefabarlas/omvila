import { render, screen } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import ContactPage from './page';

// Kural: İletişim (Iletisim.png). 6563 sayılı Kanun md. 3 tanıtıcı bilgileri; kimlik depoda değil ortamda. Telefon ve vergi
// bilgisi isteğe bağlı: tanımlı değilse satır çıkmaz.
describe('İletişim', () => {
  afterEach(() => {
    vi.unstubAllEnvs();
  });

  function renderPage(extra: Record<string, string> = {}) {
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_AD', 'Deniz Örnek');
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_ADRES', 'Örnek Sokak No 2, Ankara');
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA', 'iletisim@ornek.test');
    vi.stubEnv('NEXT_PUBLIC_ILETISIM_TELEFON', '');
    vi.stubEnv('NEXT_PUBLIC_ILETISIM_VERGI', '');
    for (const [key, value] of Object.entries(extra)) vi.stubEnv(key, value);
    return render(<ContactPage />);
  }

  it('başlık, üç kart ve hizmet sağlayıcı bilgileri', () => {
    renderPage();
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('İletişim');
    expect(screen.getAllByRole('heading', { level: 2 }).map((h) => h.textContent)).toEqual([
      'Bize yazın',
      'Randevunuzla ilgili',
      'Kişisel verileriniz',
      'Hizmet sağlayıcı bilgileri',
    ]);
    const facts = document.querySelector('dl');
    expect(Array.from(facts?.querySelectorAll('dt') ?? []).map((dt) => dt.textContent)).toEqual([
      'Ad soyad',
      'Adres',
      'E-posta',
    ]);
    expect(facts?.textContent).toContain('Deniz Örnek');
    expect(facts?.textContent).toContain('Örnek Sokak No 2, Ankara');
    const mails = screen.getAllByRole('link', { name: 'iletisim@ornek.test' });
    expect(mails).toHaveLength(2);
    expect(mails[0]?.getAttribute('href')).toBe('mailto:iletisim@ornek.test');
    expect(
      screen.getByRole('link', { name: 'KVKK aydınlatma metninde' }).getAttribute('href'),
    ).toMatch(/^\/yasal\/kvkk\/?$/);
  });

  it('telefon ve vergi bilgisi tanımlıysa gösterilir; telefon biçimlenir', () => {
    renderPage({
      NEXT_PUBLIC_ILETISIM_TELEFON: '+905321234567',
      NEXT_PUBLIC_ILETISIM_VERGI: 'Örnek Vergi Dairesi 1234567890',
    });
    const phone = screen.getByRole('link', { name: '0532 123 45 67' });
    expect(phone.getAttribute('href')).toBe('tel:+905321234567');
    expect(screen.getByText('Örnek Vergi Dairesi 1234567890')).toBeTruthy();
  });

  it('randevu soruları işletmeye; ses tonu', () => {
    const { container } = renderPage();
    expect(container.textContent).toContain('randevu aldığınız işletmeye başvurun');
    expect(container.textContent).not.toMatch(/lütfen|başarıyla|kolayca|sadece|!/i);
  });
});

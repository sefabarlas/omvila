import { render, screen, within } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { fillText, kvkk, versionText } from '@/lib/kvkk';
import KvkkPage from './page';

// Kural: KVKK aydınlatma metni (Kvkk.png). Tebliğ md. 4 öğeleri: veri sorumlusu, amaç, aktarım, toplama yöntemi ve hukuki sebep,
// md. 11 hakları; veri sorumlusunun kimliği depoda değil ortamda (docs/hukuk/aydinlatma-taslak.md).
class NoopObserver {
  observe = vi.fn();
  disconnect = vi.fn();
}

describe('KVKK aydınlatma metni', () => {
  afterEach(() => {
    vi.unstubAllEnvs();
    vi.unstubAllGlobals();
  });

  function renderPage() {
    vi.stubGlobal('IntersectionObserver', NoopObserver);
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_AD', 'Deniz Örnek');
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_ADRES', 'Örnek Sokak No 2, Ankara');
    vi.stubEnv('NEXT_PUBLIC_VERI_SORUMLUSU_EPOSTA', 'basvuru@ornek.test');
    return render(<KvkkPage />);
  }

  // Kural: acik-sorular.md H-07, kisisel-veri-envanteri.md § 5 (ürün sahibi kararı 2026-12-12): salon adına giden WhatsApp
  // mesajında telefon ve mesaj bilgileri Meta'ya (ABD) gider; veri sorumlusu salondur.
  it('yurt dışına aktarımda WhatsApp ve Meta', () => {
    renderPage();
    expect(
      screen.getByText(
        /müşterinin cep telefonu numarası ve mesajdaki bilgiler mesaj sağlayıcısı Verimor'a ve WhatsApp'ı sağlayan Meta'ya \(ABD\) aktarılır/,
      ),
    ).toBeTruthy();
    expect(screen.getByText(/Bu verilerin veri sorumlusu salondur/)).toBeTruthy();
    // Kural: KARAR-GUNLUGU K3 ve K4 (aydinlatma-taslak.md § 1, sürüm 2026-12-19): SMS seçeneği ve yurt içi gönderim.
    expect(
      screen.getByText(/WhatsApp yerine SMS seçebilirsiniz; SMS yurt içinde gönderilir\./),
    ).toBeTruthy();
  });

  // Kural: acik-sorular.md H-07 ve T-177 (ürün sahibi kararı 2026-12-14, metin 2026-12-17): giriş ve doğrulama kodu da
  // WhatsApp ile gider; telefon ve kod Meta'ya (ABD) aktarılır, bu aktarımın veri sorumlusu OMVILA'dır.
  it("doğrulama kodunun WhatsApp ile Meta'ya aktarımı", () => {
    renderPage();
    expect(
      screen.getByText(/Giriş ve doğrulama kodları SMS veya WhatsApp ile gönderilir\./),
    ).toBeTruthy();
    expect(screen.getByText(/Bu aktarımda veri sorumlusu OMVILA'dır/)).toBeTruthy();
    expect(screen.getByText(/SMS ve WhatsApp mesajı gönderimi/)).toBeTruthy();
  });

  // Kural: canli-ortam.md § 7 (açılışta kaldırılır): duyuru kayıtları canlıya taşındıktan sonra Almanya cümlesi kalmaz.
  it('açılış öncesindeki geçici sunucu cümlesi yok', () => {
    renderPage();
    const section = document.getElementById('yurt-disi');
    expect(section?.textContent).toContain("Hizmet Türkiye'deki sunucularda çalışır.");
    expect(section?.textContent).not.toMatch(/Almanya|Açılışa kadar/);
  });

  it('başlık, sürüm ve Tebliğ md. 4 bölümleri', () => {
    renderPage();
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('KVKK aydınlatma metni');
    expect(screen.getByText('Sürüm: 19 Aralık 2026')).toBeTruthy();
    const titles = screen.getAllByRole('heading', { level: 2 }).map((h) => h.textContent);
    expect(titles).toEqual([
      'Veri sorumlusu',
      'Hangi verileri, hangi amaçla işliyoruz',
      'Verileri nasıl topluyoruz',
      'Kimlere aktarıyoruz',
      'Yurt dışına aktarım',
      'Ne kadar saklıyoruz',
      'Çerezler ve yerel depolama',
      'Haklarınız',
    ]);
    const contents = screen.getByRole('navigation', { name: 'Bu sayfada' });
    expect(within(contents).getAllByRole('link')).toHaveLength(8);
    expect(within(contents).getAllByRole('link')[0]?.getAttribute('aria-current')).toBe('location');
  });

  it('veri sorumlusu ortamdan; başvuru e-postası bağlantı', () => {
    renderPage();
    const section = document.getElementById('veri-sorumlusu');
    expect(section?.textContent).toContain('Deniz Örnek, Örnek Sokak No 2, Ankara');
    const links = screen.getAllByRole('link', { name: 'basvuru@ornek.test' });
    expect(links.length).toBeGreaterThanOrEqual(2);
    expect(links[0]?.getAttribute('href')).toBe('mailto:basvuru@ornek.test');
    expect(document.body.textContent).not.toMatch(/\{[A-Z_]+\}/);
  });

  it('her işleme amacı için hukuki sebep; açılış duyurusu açık rızaya dayanır', () => {
    renderPage();
    const table = screen.getByRole('table');
    const rows = within(table).getAllByRole('row').slice(1);
    expect(rows).toHaveLength(7);
    for (const row of rows) expect(row.textContent).toMatch(/md\. 5|Açık rıza/);
    expect(rows[0]?.textContent).toContain('IP adresi');
    expect(rows[0]?.textContent).toContain('Açık rıza');
  });

  it('ses tonu: yasaklı sözcük, ünlem ve köşeli yer tutucu yok', () => {
    const all = JSON.stringify(kvkk);
    expect(all).not.toMatch(/lütfen|başarıyla|kolayca|sadece|!/i);
    expect(all).not.toMatch(/\[[A-ZÇĞİÖŞÜ ]+\]/);
  });
});

describe('fillText ve versionText', () => {
  const who = { name: 'Deniz Örnek', address: 'Ankara', email: 'a@b.test' };

  it('{EPOSTA} ayrı parça, diğerleri metne yerleşir', () => {
    expect(fillText('Sorumlu: {AD_SOYAD}, {ADRES}. İletişim: {EPOSTA}.', who)).toEqual([
      { text: 'Sorumlu: Deniz Örnek, Ankara. İletişim: ' },
      { email: 'a@b.test' },
      { text: '.' },
    ]);
  });

  it('sürüm tarihi Türkçe ay adıyla', () => {
    expect(versionText('2026-12-03')).toBe('3 Aralık 2026');
    expect(versionText('2027-01-15')).toBe('15 Ocak 2027');
  });
});

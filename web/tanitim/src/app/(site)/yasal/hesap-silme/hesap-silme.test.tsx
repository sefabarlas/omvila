import { render, screen, within } from '@testing-library/react';
import { afterEach, describe, expect, it, vi } from 'vitest';
import { accountDeletion } from '@/lib/account-deletion';
import { site } from '@/lib/site';
import AccountDeletionPage from './page';

// Kural: hesap silme sayfası (HesapSilme.png; Google Play hesap silme bağlantısı, magaza-yayini.md § 8 R3). Uygulamadaki
// silme yolu müşteri uygulamasıyla aynı (İzinlerim › Hesabımı ve verilerimi sil); başvuru destek adresine; süreler
// sureler-ve-ayarlar.md ile aynı (site.json); müşteri verisi salona aittir (urun-kurallari.md, guvenlik-kvkk.md).
class NoopObserver {
  observe = vi.fn();
  disconnect = vi.fn();
}

describe('Hesap silme', () => {
  afterEach(() => {
    vi.unstubAllGlobals();
  });

  function renderPage() {
    vi.stubGlobal('IntersectionObserver', NoopObserver);
    return render(<AccountDeletionPage />);
  }

  function sectionText(id: string): string {
    return document.getElementById(id)?.textContent ?? '';
  }

  it('başlık, sürüm, bölümler ve bölüm listesi', () => {
    renderPage();
    expect(screen.getByRole('heading', { level: 1 }).textContent).toBe('Hesap silme');
    expect(screen.getByText('Sürüm: 18 Aralık 2026')).toBeTruthy();
    const titles = screen.getAllByRole('heading', { level: 2 }).map((h) => h.textContent);
    expect(titles).toEqual(accountDeletion.sections.map((s) => s.title));
    const contents = screen.getByRole('navigation', { name: 'Bu sayfada' });
    expect(within(contents).getAllByRole('link')).toHaveLength(accountDeletion.sections.length);
  });

  it('müşteri uygulamasındaki adımlar numaralı ve uygulamadaki adlarla', () => {
    renderPage();
    const section = document.getElementById('omvila');
    if (!section) throw new Error('OMVILA bölümü yok');
    const steps = within(section)
      .getAllByRole('listitem')
      .map((li) => li.textContent);
    expect(section.querySelector('ol')).toBeTruthy();
    expect(steps.join(' ')).toContain('İzinlerim (KVKK)');
    expect(steps.join(' ')).toContain('Hesabımı ve verilerimi sil');
    expect(steps.join(' ')).toContain('Kodla onayla ve sil');
    expect(sectionText('omvila')).toContain('geri alınamaz');
  });

  it('İşletme (R1, T-179): kodla onay; personelde ad ve telefon silinir, sahip kapatma talebi oluşturur', () => {
    renderPage();
    const text = sectionText('isletme');
    expect(text).toContain('Menü › Hesap › Hesabı sil');
    expect(text).toContain('doğrulama koduyla onaylarsınız');
    expect(text).toContain('üyeliğiniz sona erer');
    expect(text).toContain("adınız ve telefonunuz OMVILA'dan silinir");
    expect(text).toContain('personel kaydınız');
    expect(text).toContain('kapatma talebi');
    expect(text).toContain(`${String(site.cancelledArchiveDays)} gün açık kalır`);
  });

  it('e-postayla başvuru destek adresine; telefon numarası istenir', () => {
    renderPage();
    const section = document.getElementById('e-posta');
    if (!section) throw new Error('E-posta bölümü yok');
    expect(
      within(section).getByRole('link', { name: site.supportEmail }).getAttribute('href'),
    ).toBe(`mailto:${site.supportEmail}`);
    expect(section.textContent).toContain('cep telefonu numarası');
    expect(section.textContent).toContain(`${String(site.deletionRequestDueDays)} gün içinde`);
  });

  it('saklama süreleri ayardan; salon kayıtları salona ait', () => {
    renderPage();
    const text = sectionText('saklananlar');
    expect(text).toContain('veri sorumlusu salondur');
    expect(text).toContain(
      `(${site.transactionRetentionYearsOptions.join(', ').replace(/, (\d+)$/, ' veya $1')} yıl)`,
    );
    expect(text).toContain(`${String(site.auditLogRetentionYears)} yıl`);
    expect(text).toContain(`${String(site.outboxRetentionDays)} gün sonra`);
    expect(
      screen.getByRole('link', { name: 'KVKK aydınlatma metninde' }).getAttribute('href'),
    ).toMatch(/^\/yasal\/kvkk\/?$/);
    expect(document.body.textContent).not.toMatch(/\{[A-Z_]+\}|\]\(/);
  });

  it('söz verme sınırları ve ses tonu', () => {
    const all = JSON.stringify(accountDeletion);
    // Kanal adı vaat edilmez (WhatsApp T-177); ödeme yok.
    expect(all).not.toMatch(/whatsapp|kredi kart|kartla öde/i);
    expect(all).not.toMatch(/lütfen|başarıyla|kolayca|sadece|!/i);
    expect(all).not.toMatch(/\[[A-ZÇĞİÖŞÜ ]+\]/);
  });
});

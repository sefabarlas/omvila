import { render, screen, within } from '@testing-library/react';
import { describe, expect, it, vi } from 'vitest';
import { businessTypeList } from '@/lib/business-types';
import { businessTypeMetadata } from '@/lib/metadata';
import { BusinessTypePage } from './BusinessTypePage';
import { SiteFooter } from './SiteFooter';

describe.each(businessTypeList)('işletme türü: $slug', (type) => {
  it('açılış, örnek hizmetler, üç kart ve kayıt bağlantısı', () => {
    vi.stubEnv('NEXT_PUBLIC_PANEL_URL', 'https://salon.example.test');
    render(<BusinessTypePage type={type} />);
    expect(screen.getByRole('heading', { level: 1, name: type.title })).toBeTruthy();
    const rows = screen.getAllByRole('listitem').map((row) => row.textContent);
    for (const service of type.services) {
      expect(rows).toContain(`${service.name}${String(service.minutes)} dk`);
    }
    for (const item of type.day) {
      expect(screen.getByRole('heading', { level: 3, name: item.title })).toBeTruthy();
    }
    for (const link of screen.getAllByRole('link', { name: /Ücretsiz dene/ })) {
      expect(link.getAttribute('href')).toBe('https://salon.example.test/kayit');
    }
  });

  it('kapora bölümü, berberde kapıda sıra', () => {
    render(<BusinessTypePage type={type} />);
    const queue = screen.queryByRole('heading', { name: /Sırada kim var/ });
    const deposit = screen.queryByRole('link', { name: /Kaporanın nasıl çalıştığını görün/ });
    expect(queue !== null).toBe(type.slug === 'berber');
    expect(deposit !== null).toBe(type.slug !== 'berber');
  });

  it('WhatsApp, kart ödemesi, keşif, sağlık ölçümü ve yasak üslup yok', () => {
    const { container } = render(<BusinessTypePage type={type} />);
    const text = container.textContent;
    expect(text).not.toMatch(/whatsapp|kredi kartı|yakınınızdaki|yakında/i);
    // Sağlık verisi yalnız "yazılamaz" diyen soruda anılır (KisiselAntrenor.png, onaylı metin): cevap "Hayır." ile başlar.
    const refused = type.questions.filter((item) => /kilo|ölçü/i.test(item.question));
    for (const item of refused) expect(item.answer).toMatch(/^Hayır\. .*sağlık bilgisi/);
    const rest = refused.reduce((value, item) => value.replaceAll(item.question, ''), text);
    expect(rest).not.toMatch(/kilo|ölçüm|beslenme planı/i);
    expect(text).not.toMatch(/!|lütfen|başarıyla|kolayca|sadece/i);
  });

  it('başlık ve açıklama arama sonucuna sığar, canonical kendi adresi', () => {
    const metadata = businessTypeMetadata(type);
    expect(type.metaTitle.length).toBeLessThanOrEqual(60);
    expect(type.metaDescription.length).toBeLessThanOrEqual(160);
    expect(metadata.alternates?.canonical).toMatch(new RegExp(`/${type.slug}/$`));
  });

  it('alt bilgide bağlantısı var', () => {
    render(<SiteFooter />);
    const nav = screen.getByRole('navigation', { name: 'İşletme türleri' });
    const link = within(nav).getByRole('link', { name: type.name });
    expect(link.getAttribute('href')).toMatch(new RegExp(`^/${type.slug}/?$`));
  });
});

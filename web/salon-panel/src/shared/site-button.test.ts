import { afterEach, describe, expect, it } from 'vitest';
import {
  buildSiteButtonHtml,
  defaultSiteButtonLabel,
  normalizeSiteButtonLabel,
  readSiteButtonColors,
  siteButtonLabelMax,
} from './site-button';

// Kural: salon-paneli/AyarlarRezervasyon ("Sitenize randevu butonu", yol haritası C5), bildirim-dagitim/BaglantiKiti
// (3 · Siteye randevu butonu). Kod satır içi stilli düz bir bağlantıdır: betik, çerçeve, çerez ve izleme yoktur; yalnız
// salonun kendi rezervasyon bağlantısını yeni sekmede açar (kural 2: keşif yok). Renkler açık tema tokenlarından.

afterEach(() => {
  document.documentElement.removeAttribute('data-theme');
  document.documentElement.removeAttribute('style');
});

const colors = { background: '#0F6D64', color: '#FFFFFF' };

describe('site butonu kodu', () => {
  it('salonun bağlantısına giden, yeni sekmede açılan düz bir bağlantı', () => {
    const html = buildSiteButtonHtml({
      url: 'https://randevu.omvila.com.tr/kuafor-defne',
      label: 'Online randevu al',
      colors,
    });
    expect(html.startsWith('<a href="https://randevu.omvila.com.tr/kuafor-defne"')).toBe(true);
    expect(html).toContain('target="_blank" rel="noopener"');
    expect(html).toContain('background:#0F6D64;color:#FFFFFF;');
    expect(html.endsWith('Online randevu al</a>')).toBe(true);
    expect(html).not.toMatch(/<script|<iframe|onclick|cookie|utm_/i);
    expect(html).not.toContain('\n');
  });

  it('yazı ve adres HTML olarak kaçırılır', () => {
    const html = buildSiteButtonHtml({
      url: 'https://randevu.omvila.com.tr/a"b',
      label: '<b>Randevu & bilgi</b>',
      colors,
    });
    expect(html).toContain('href="https://randevu.omvila.com.tr/a&quot;b"');
    expect(html).toContain('&lt;b&gt;Randevu &amp; bilgi&lt;/b&gt;</a>');
  });

  it('boş yazı varsayılana döner, uzun yazı kısaltılır, boşluklar sadeleşir', () => {
    expect(normalizeSiteButtonLabel('   ')).toBe(defaultSiteButtonLabel);
    expect(normalizeSiteButtonLabel('  Randevu   al ')).toBe('Randevu al');
    expect(normalizeSiteButtonLabel('a'.repeat(40))).toHaveLength(siteButtonLabelMax);
  });

  it('renkleri koyu temada da açık tema tokenlarından okur', () => {
    const root = document.documentElement;
    root.style.setProperty('--marka', '#0F6D64');
    root.style.setProperty('--marka-ustu', '#FFFFFF');
    root.dataset.theme = 'dark';
    expect(readSiteButtonColors('petrol', root)).toEqual(colors);
    expect(root.dataset.theme).toBe('dark');
  });
});

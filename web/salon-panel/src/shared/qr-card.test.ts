import { afterEach, describe, expect, it, vi } from 'vitest';
import { drawQrCard, qrCardFileName, qrCardHint, qrModules, readQrCardColors } from './qr-card';
import { fitText, wrapText } from './share-image';
import type { QrCardColors } from './qr-card';

// Kural: design/ekranlar/bildirim-dagitim/QrKart.png (QR masa kartı), T-40 (2), T-41 (8). QR sunucunun verdiği tam
// rezervasyon adresini taşır (Tenancy:BookingPageBaseUrl + slug); kart temadan bağımsız açık renklerle çizilir.

const measure = (text: string) => text.length * 10;

afterEach(() => {
  document.documentElement.removeAttribute('data-theme');
  document.documentElement.removeAttribute('style');
});

describe('QR masa kartı', () => {
  it('QR matrisi kare ve adres uzadıkça büyür', () => {
    const short = qrModules('https://randevu.omvila.com.tr/kd');
    const long = qrModules(`https://randevu.test.omvila.com.tr/${'a'.repeat(60)}`);
    expect(short.every((row) => row.length === short.length)).toBe(true);
    expect(long.length).toBeGreaterThan(short.length);
  });

  it('dosya adı bağlantı adından', () => {
    expect(qrCardFileName('https://randevu.omvila.com.tr/kuafor-defne')).toBe(
      'kuafor-defne-qr-kart.png',
    );
    expect(qrCardFileName('https://randevu.test.omvila.com.tr/kuafor-defne/')).toBe(
      'kuafor-defne-qr-kart.png',
    );
  });

  it('başlık satırlara bölünür, sığmayan metin "…" ile kısalır', () => {
    expect(wrapText(measure, 'Sıradaki randevunuzu şimdi alın', 200)).toEqual([
      'Sıradaki randevunuzu',
      'şimdi alın',
    ]);
    expect(fitText(measure, 'Kuaför Defne', 200)).toBe('Kuaför Defne');
    expect(fitText(measure, 'Kuaför Defne Güzellik Merkezi', 100)).toBe('Kuaför De…');
  });

  it('koyu temada da açık tema değerlerini okur ve temayı geri koyar', () => {
    const root = document.documentElement;
    root.dataset.theme = 'dark';
    const seen: (string | undefined)[] = [];
    const original = window.getComputedStyle.bind(window);
    const spy = vi.spyOn(window, 'getComputedStyle').mockImplementation((element) => {
      seen.push((element as HTMLElement).dataset.theme);
      return original(element);
    });
    try {
      readQrCardColors(root);
    } finally {
      spy.mockRestore();
    }
    expect(seen).toEqual(['light']);
    expect(root.dataset.theme).toBe('dark');
  });

  it('kartta marka, başlık, adres, açıklama ve QR modülleri çizilir', () => {
    const texts: string[] = [];
    let modules = 0;
    let font = '';
    // Yazı genişliği: karakter başına yazı boyutunun yarısı.
    const size = () => Number(/(\d+)px/.exec(font)?.[1] ?? 0);
    const ctx = new Proxy(
      {
        measureText: (text: string) => ({ width: (text.length * size()) / 2 }),
        fillText: (text: string) => texts.push(text),
        rect: () => (modules += 1),
      },
      {
        get: (target, key) =>
          key in target ? target[key as keyof typeof target] : () => undefined,
        set: (_target, key, value) => {
          if (key === 'font') {
            font = String(value);
          }
          return true;
        },
      },
    ) as unknown as CanvasRenderingContext2D;
    const colors = Object.fromEntries(
      ['cover', 'accent', 'page', 'card', 'badge', 'badgeText', 'onCover', 'text', 'muted'].map(
        (key) => [key, key],
      ),
    ) as QrCardColors;
    const url = 'https://randevu.omvila.com.tr/kuafor-defne';
    drawQrCard(ctx, { url, brandName: 'Kuaför Defne', colors, family: 'sans-serif' });

    expect(texts).toEqual([
      'KD',
      'Kuaför Defne',
      'Sıradaki randevunuzu',
      'şimdi alın',
      'randevu.omvila.com.tr/kuafor-defne',
      qrCardHint,
    ]);
    const dark = qrModules(url).flat().filter(Boolean).length;
    expect(modules).toBe(dark);
  });
});

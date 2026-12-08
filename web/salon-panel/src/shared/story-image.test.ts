import { describe, expect, it } from 'vitest';
import {
  drawStoryImage,
  shadowColor,
  storyFileName,
  storyFooter,
  storyStickerHint,
} from './story-image';
import type { StoryColors } from './story-image';

// Kural: design/ekranlar/bildirim-dagitim/Hikaye.png (Hikâye görseli), T-40. Görselde QR yok; salon bağlantı
// çıkartmasını beyaz kutunun üstüne koyar, kutuda sunucunun verdiği adres yazar. Şube adı yalnız verilirse yazar.

function recordingContext() {
  const texts: string[] = [];
  const images: unknown[] = [];
  let font = '';
  const size = () => Number(/(\d+)px/.exec(font)?.[1] ?? 0);
  const ctx = new Proxy(
    {
      measureText: (text: string) => ({ width: (text.length * size()) / 2 }),
      fillText: (text: string) => texts.push(text),
      drawImage: (image: unknown) => images.push(image),
    },
    {
      get: (target, key) => (key in target ? target[key as keyof typeof target] : () => undefined),
      set: (_target, key, value) => {
        if (key === 'font') {
          font = String(value);
        }
        return true;
      },
    },
  ) as unknown as CanvasRenderingContext2D;
  return { ctx, texts, images };
}

const colors = Object.fromEntries(
  ['page', 'text', 'muted', 'cover', 'accent', 'onCover', 'card', 'shadow'].map((key) => [
    key,
    key,
  ]),
) as StoryColors;

describe('Hikâye görseli', () => {
  it('dosya adı bağlantı adından', () => {
    expect(storyFileName('https://randevu.omvila.com.tr/kuafor-defne')).toBe(
      'kuafor-defne-hikaye.png',
    );
  });

  it('gölge tokenından ilk rengi alır', () => {
    expect(shadowColor('0 24px 48px rgba(11, 59, 55, 0.18), 0 4px 12px rgba(0, 0, 0, 0.1)')).toBe(
      'rgba(11, 59, 55, 0.18)',
    );
    expect(shadowColor('none')).toBe('transparent');
  });

  it('marka, şube, başlık, çıkartma yeri, adres ve alt satır çizilir', () => {
    const { ctx, texts, images } = recordingContext();
    const emblem = {} as CanvasImageSource;
    drawStoryImage(ctx, {
      url: 'https://randevu.omvila.com.tr/kuafor-defne',
      brandName: 'Kuaför Defne',
      branchName: 'Kadıköy',
      colors,
      family: 'sans-serif',
      emblem,
    });
    expect(texts).toEqual([
      'KD',
      'Kuaför Defne',
      'Kadıköy',
      'Online',
      'randevu',
      'açıldı',
      storyStickerHint,
      'randevu.omvila.com.tr/kuafor-defne',
      storyFooter,
    ]);
    expect(images).toEqual([emblem]);
  });

  it('şube adı verilmezse yazmaz', () => {
    const { ctx, texts } = recordingContext();
    drawStoryImage(ctx, {
      url: 'https://randevu.omvila.com.tr/kuafor-defne',
      brandName: 'Kuaför Defne',
      colors,
      family: 'sans-serif',
    });
    expect(texts.slice(0, 3)).toEqual(['KD', 'Kuaför Defne', 'Online']);
  });
});

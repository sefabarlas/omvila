import { describe, expect, it } from 'vitest';
import { drawStory, storyFileName, storyFooter, storyStickerHint } from './story-image';
import type { StoryColors } from './story-image';

// Kural: design/ekranlar/bildirim-dagitim/Hikaye.png (hikâye görseli), T-40 (2). Adres sunucunun verdiği bağlantı;
// bağlantı bütün şubeler için ortak olduğundan şube adı yalnız tek şubeli markada yazar.

function fakeContext() {
  const texts: string[] = [];
  const images: unknown[] = [];
  let font = '';
  // Yazı genişliği: karakter başına yazı boyutunun yarısı.
  const size = () => Number(/(\d+)px/.exec(font)?.[1] ?? 0);
  const target = {
    measureText: (text: string) => ({ width: (text.length * size()) / 2 }),
    fillText: (text: string) => texts.push(text),
    drawImage: (image: unknown) => images.push(image),
  };
  const ctx = new Proxy(target, {
    get: (object, key) => (key in object ? object[key as keyof typeof object] : () => undefined),
    set: (_object, key, value) => {
      if (key === 'font') {
        font = String(value);
      }
      return true;
    },
  }) as unknown as CanvasRenderingContext2D;
  return { ctx, texts, images };
}

const colors = Object.fromEntries(
  ['page', 'accent', 'cover', 'onCover', 'text', 'muted', 'sticker', 'stickerText'].map((key) => [
    key,
    key,
  ]),
) as StoryColors;
const url = 'https://randevu.omvila.com.tr/kuafor-defne';

describe('hikâye görseli', () => {
  it('dosya adı bağlantı adından', () => {
    expect(storyFileName(url)).toBe('kuafor-defne-hikaye.png');
  });

  it('marka, şube, başlık, çıkartma yeri, adres ve OMVILA imzası çizilir', () => {
    const { ctx, texts, images } = fakeContext();
    const emblem = {} as CanvasImageSource;
    drawStory(ctx, {
      url,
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

  it('çok şubeli markada şube adı yazmaz; amblem yüklenemezse imza yalnız yazı', () => {
    const { ctx, texts, images } = fakeContext();
    drawStory(ctx, {
      url,
      brandName: 'Kuaför Defne',
      branchName: null,
      colors,
      family: 'sans-serif',
      emblem: null,
    });
    expect(texts).not.toContain('Kadıköy');
    expect(texts).toContain(storyFooter);
    expect(images).toEqual([]);
  });
});

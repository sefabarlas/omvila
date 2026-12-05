import emblemUrl from '@omvila/design-tokens/assets/logos/omvila-amblem.svg';
import { initials } from '@omvila/ui-web/format';
import { displayUrl } from './booking-link';
import {
  fitText,
  fontFamily,
  loadFonts,
  readLightTokens,
  renderPng,
  roundedRect,
  shareFileName,
  tiltedShape,
  wrapText,
} from './share-image';

/**
 * Hikâye görseli (design/ekranlar/bildirim-dagitim/Hikaye.png): sosyal medya hikâyesi boyutunda (1080 × 1920) PNG.
 * Salon görseli paylaşır, bağlantıyı hikâyenin bağlantı çıkartmasıyla ekler; görselin üstündeki adres çıkartmanın
 * yerini gösterir. Adres sunucunun verdiği bağlantıdır (`Tenancy:BookingPageBaseUrl` + slug).
 */

export const storyHeadline = 'Online randevu açıldı';
export const storyStickerHint = 'Bağlantı çıkartmasını buraya koyun';
export const storyFooter = 'Randevular OMVILA ile';

const width = 1080;
const height = 1920;

const colorTokens = {
  page: 'blok-kum',
  accent: 'kapak-mercan',
  cover: 'kapak-petrol',
  onCover: 'metin-ters',
  text: 'blok-kum-metin',
  muted: 'metin-ikincil',
  sticker: 'zemin-yukseltilmis',
  stickerText: 'metin',
} as const;

export type StoryColors = Record<keyof typeof colorTokens, string>;

export function readStoryColors(root?: HTMLElement): StoryColors {
  return readLightTokens(colorTokens, root);
}

/** "https://randevu.omvila.com.tr/kuafor-defne" → "kuafor-defne-hikaye.png" */
export function storyFileName(url: string): string {
  return shareFileName(url, 'hikaye');
}

export interface StoryInput {
  url: string;
  brandName: string;
  /** Bağlantı bütün şubeler için ortak: şube adı yalnız tek şubeli markada yazar (T-40). */
  branchName: string | null;
  colors: StoryColors;
  family: string;
  emblem: CanvasImageSource | null;
}

/** Görseli tuvale çizer; tuval `width × height` birimindedir. */
export function drawStory(ctx: CanvasRenderingContext2D, input: StoryInput) {
  const { url, brandName, branchName, colors, family, emblem } = input;
  const font = (weight: number, size: number) => `${String(weight)} ${String(size)}px ${family}`;
  const measure = (text: string) => ctx.measureText(text).width;

  ctx.fillStyle = colors.page;
  ctx.fillRect(0, 0, width, height);
  tiltedShape(ctx, { cx: 980, cy: 120, w: 330, h: 380, radius: 110, angle: -13 }, colors.accent);
  tiltedShape(ctx, { cx: 990, cy: 1380, w: 760, h: 760, radius: 190, angle: 15 }, colors.cover);

  // Marka rozeti, adı ve şube.
  roundedRect(ctx, 96, 220, 110, 110, 28);
  ctx.fillStyle = colors.cover;
  ctx.fill();
  ctx.fillStyle = colors.onCover;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.font = font(800, 40);
  ctx.fillText(initials(brandName), 151, 277);

  ctx.textAlign = 'left';
  ctx.textBaseline = 'alphabetic';
  ctx.fillStyle = colors.text;
  ctx.font = font(700, 44);
  ctx.fillText(fitText(measure, brandName, 600), 231, branchName ? 272 : 290);
  if (branchName) {
    ctx.fillStyle = colors.muted;
    ctx.font = font(400, 32);
    ctx.fillText(fitText(measure, branchName, 600), 231, 315);
  }

  ctx.fillStyle = colors.text;
  // Tasarımdaki başlık sıkışık harf aralıklı.
  ctx.font = font(800, 136);
  ctx.letterSpacing = '-6px';
  wrapText(measure, storyHeadline, 700).forEach((line, index) => {
    ctx.fillText(line, 92, 565 + index * 128);
  });
  ctx.letterSpacing = '0px';

  // Bağlantı çıkartmasının yeri.
  roundedRect(ctx, 96, 1422, 888, 138, 69);
  ctx.fillStyle = colors.sticker;
  ctx.fill();
  ctx.fillStyle = colors.muted;
  ctx.font = font(600, 30);
  ctx.fillText(storyStickerHint, 146, 1485);
  const address = displayUrl(url);
  ctx.fillStyle = colors.stickerText;
  let size = 48;
  ctx.font = font(800, size);
  while (size > 28 && measure(address) > 790) {
    size -= 2;
    ctx.font = font(800, size);
  }
  ctx.fillText(fitText(measure, address, 790), 146, 1530);

  if (emblem) {
    ctx.drawImage(emblem, 96, 1724, 48, 48);
  }
  ctx.fillStyle = colors.text;
  ctx.font = font(600, 32);
  ctx.fillText(storyFooter, emblem ? 160 : 96, 1760);
}

function loadEmblem(): Promise<HTMLImageElement | null> {
  const image = new Image();
  image.src = emblemUrl;
  return image.decode().then(
    () => image,
    () => null,
  );
}

/** Hikâye görselini PNG olarak üretir (1080 × 1920; hikâye boyutu, ölçek yok). */
export async function renderStory(
  url: string,
  brandName: string,
  branchName: string | null,
): Promise<Blob> {
  const family = fontFamily();
  const [emblem] = await Promise.all([loadEmblem(), loadFonts(family, [400, 600, 700, 800])]);
  const colors = readStoryColors();
  return renderPng({ width, height, scale: 1 }, (ctx) => {
    drawStory(ctx, { url, brandName, branchName, colors, family, emblem });
  });
}

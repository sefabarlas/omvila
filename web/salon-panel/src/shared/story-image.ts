import emblemUrl from '@omvila/design-tokens/assets/logos/omvila-amblem.svg';
import { initials } from '@omvila/ui-web/format';
import { displayUrl } from './booking-link';
import {
  bookingSlug,
  fitText,
  fontFamily,
  loadFonts,
  readLightTokens,
  renderPng,
  roundedRect,
  wrapText,
} from './share-image';

/**
 * Hikâye görseli (design/ekranlar/bildirim-dagitim/Hikaye.png): salonun Instagram hikâyesinde paylaştığı 1080 × 1920
 * px görsel. QR yoktur; salon, bağlantıyı Instagram'ın bağlantı çıkartmasıyla beyaz kutunun üstüne koyar. Kutuda
 * sunucunun verdiği adres yazar (`Tenancy:BookingPageBaseUrl` + slug); adres kodda yazılmaz.
 */

export const storyTitle = 'Online randevu açıldı';
export const storyStickerHint = 'Bağlantı çıkartmasını buraya koyun';
export const storyFooter = 'Randevular OMVILA ile';

const width = 1080;
const height = 1920;

/** Görselde kullanılan semantik tokenlar; temadan bağımsız açık tema değerleri okunur. */
const colorTokens = {
  page: 'blok-kum',
  text: 'blok-kum-metin',
  muted: 'metin-ikincil',
  cover: 'kapak-petrol',
  accent: 'kapak-mercan',
  onCover: 'metin-ters',
  card: 'zemin-yukseltilmis',
  shadow: 'golge-lg',
} as const;

export type StoryColors = Record<keyof typeof colorTokens, string>;

export function readStoryColors(root: HTMLElement = document.documentElement): StoryColors {
  return readLightTokens(colorTokens, root);
}

/** "https://randevu.omvila.com.tr/kuafor-defne" → "kuafor-defne-hikaye.png" */
export function storyFileName(url: string): string {
  return `${bookingSlug(displayUrl(url))}-hikaye.png`;
}

/** Gölge tokenının ilk katmanındaki renk ("0 24px 48px rgba(…), …" → "rgba(…)"). */
export function shadowColor(shadow: string): string {
  return /rgba?\([^)]*\)/.exec(shadow)?.[0] ?? 'transparent';
}

export interface StoryInput {
  url: string;
  brandName: string;
  /** Tek şubeli markada şube adı; bağlantı marka düzeyinde olduğundan çok şubede yazılmaz. */
  branchName?: string | undefined;
  colors: StoryColors;
  family: string;
  emblem?: CanvasImageSource | undefined;
}

/** Görseli tuvale çizer; tuval 1080 × 1920 birime göre ölçeklenmiş olmalıdır. */
export function drawStoryImage(ctx: CanvasRenderingContext2D, input: StoryInput) {
  const { url, brandName, branchName, colors, family, emblem } = input;
  const font = (weight: number, size: number) => `${String(weight)} ${String(size)}px ${family}`;
  const measure = (text: string) => ctx.measureText(text).width;

  ctx.fillStyle = colors.page;
  ctx.fillRect(0, 0, width, height);

  // Sağ üstte eğik mercan, sağ altta eğik petrol şekil; ikisi de kenardan taşar.
  ctx.save();
  ctx.translate(1010, 110);
  ctx.rotate((-13 * Math.PI) / 180);
  roundedRect(ctx, -210, -260, 440, 460, 90);
  ctx.fillStyle = colors.accent;
  ctx.fill();
  ctx.restore();

  ctx.save();
  ctx.translate(1000, 1380);
  ctx.rotate((15 * Math.PI) / 180);
  roundedRect(ctx, -360, -400, 760, 800, 190);
  ctx.fillStyle = colors.cover;
  ctx.fill();
  ctx.restore();

  // Marka rozeti, adı ve (tek şubede) şube adı.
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
  const hasBranch = branchName !== undefined && branchName !== '';
  ctx.fillText(fitText(measure, brandName, 540), 230, hasBranch ? 272 : 290);
  if (hasBranch) {
    ctx.fillStyle = colors.muted;
    ctx.font = font(400, 32);
    ctx.fillText(fitText(measure, branchName, 540), 230, 315);
  }

  // Başlık.
  ctx.fillStyle = colors.text;
  ctx.font = font(800, 132);
  ctx.letterSpacing = '-5px';
  wrapText(measure, storyTitle, 640).forEach((line, index) => {
    ctx.fillText(line, 96, 565 + index * 130);
  });
  ctx.letterSpacing = '0px';

  // Bağlantı çıkartmasının yeri: gölgeli beyaz kutu.
  ctx.save();
  ctx.shadowColor = shadowColor(colors.shadow);
  ctx.shadowBlur = 48;
  ctx.shadowOffsetY = 24;
  roundedRect(ctx, 96, 1422, 888, 138, 69);
  ctx.fillStyle = colors.card;
  ctx.fill();
  ctx.restore();

  ctx.fillStyle = colors.muted;
  ctx.font = font(500, 30);
  ctx.fillText(storyStickerHint, 145, 1484);
  const address = displayUrl(url);
  ctx.fillStyle = colors.text;
  let size = 44;
  ctx.font = font(800, size);
  while (size > 28 && measure(address) > 790) {
    size -= 1;
    ctx.font = font(800, size);
  }
  ctx.fillText(fitText(measure, address, 790), 145, 1526);

  // Alt satır: OMVILA amblemi.
  if (emblem) {
    ctx.drawImage(emblem, 94, 1722, 50, 50);
  }
  ctx.fillStyle = colors.text;
  ctx.font = font(700, 30);
  ctx.fillText(storyFooter, 160, 1758);
}

function loadImage(src: string): Promise<HTMLImageElement> {
  const image = new Image();
  image.src = src;
  return image.decode().then(() => image);
}

/** Görseli PNG olarak üretir (1080 × 1920 px). */
export async function renderStoryImage(
  url: string,
  brandName: string,
  branchName?: string,
): Promise<Blob> {
  const family = fontFamily();
  const [emblem] = await Promise.all([
    loadImage(emblemUrl),
    loadFonts(family, [400, 500, 700, 800]),
  ]);
  const colors = readStoryColors();
  return renderPng(width, height, 1, (ctx) => {
    drawStoryImage(ctx, { url, brandName, branchName, colors, family, emblem });
  });
}

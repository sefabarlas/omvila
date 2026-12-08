import { initials } from '@omvila/ui-web/format';
import { encode } from 'uqr';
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

export { fitText, wrapText };

/**
 * QR masa kartı (design/ekranlar/bildirim-dagitim/QrKart.png): salonun rezervasyon bağlantısını taşıyan, yazdırılmaya
 * hazır PNG. Kart tasarımdaki 420 × 595 birimlik düzenle çizilir ve yazdırmada keskin kalsın diye `scale` katıyla
 * büyütülür. QR yalnız sunucunun verdiği tam adresi taşır (`Tenancy:BookingPageBaseUrl` + slug); adres kodda yazılmaz.
 */

export const qrCardTitle = 'Sıradaki randevunuzu şimdi alın';
export const qrCardHint = 'Kameranızı koda tutun · uygulama gerekmez';

const width = 420;
const height = 595;
const defaultScale = 4;

/** Kartta kullanılan semantik tokenlar. Kart temadan bağımsızdır: koyu temada da açık tema değerleri okunur. */
const colorTokens = {
  cover: 'kapak-petrol',
  accent: 'kapak-mercan',
  page: 'zemin',
  card: 'zemin-yukseltilmis',
  badge: 'blok-kum',
  badgeText: 'blok-kum-metin',
  onCover: 'metin-ters',
  text: 'metin',
  muted: 'metin-ikincil',
} as const;

export type QrCardColors = Record<keyof typeof colorTokens, string>;

/** QR modül matrisi; hata düzeltme M (masa kartı kirlenebilir), sessiz bölgeyi kart beyazlığı sağlar. */
export function qrModules(url: string): boolean[][] {
  return encode(url, { ecc: 'M', border: 0 }).data;
}

/** "https://randevu.omvila.com.tr/kuafor-defne" → "kuafor-defne-qr-kart.png" */
export function qrCardFileName(url: string): string {
  return `${bookingSlug(displayUrl(url))}-qr-kart.png`;
}

/** Kartın renklerini açık temada okur (kart temadan bağımsızdır). */
export function readQrCardColors(root: HTMLElement = document.documentElement): QrCardColors {
  return readLightTokens(colorTokens, root);
}

export interface QrCardInput {
  url: string;
  brandName: string;
  colors: QrCardColors;
  family: string;
}

/** Kartı tuvale çizer; tuval `width × height` birimine göre ölçeklenmiş olmalıdır. */
export function drawQrCard(ctx: CanvasRenderingContext2D, input: QrCardInput) {
  const { url, brandName, colors, family } = input;
  const font = (weight: number, size: number) => `${String(weight)} ${String(size)}px ${family}`;
  const measure = (text: string) => ctx.measureText(text).width;

  ctx.fillStyle = colors.page;
  ctx.fillRect(0, 0, width, height);

  // Kapak: alt köşeleri yuvarlak petrol alan ve sağ üstte eğik mercan şekil.
  ctx.save();
  roundedRect(ctx, 0, 0, width, 250, [0, 0, 36, 36]);
  ctx.fillStyle = colors.cover;
  ctx.fill();
  ctx.clip();
  ctx.translate(372, 112);
  ctx.rotate((14 * Math.PI) / 180);
  roundedRect(ctx, -62, -78, 150, 156, 40);
  ctx.fillStyle = colors.accent;
  ctx.fill();
  ctx.restore();

  // Marka rozeti ve adı.
  roundedRect(ctx, 32, 36, 40, 40, 10);
  ctx.fillStyle = colors.badge;
  ctx.fill();
  ctx.fillStyle = colors.badgeText;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.font = font(800, 15);
  ctx.fillText(initials(brandName), 52, 57);

  ctx.textAlign = 'left';
  ctx.fillStyle = colors.onCover;
  ctx.font = font(700, 16);
  ctx.fillText(fitText(measure, brandName, 300), 84, 57);

  ctx.font = font(800, 28);
  ctx.textBaseline = 'alphabetic';
  wrapText(measure, qrCardTitle, 300).forEach((line, index) => {
    ctx.fillText(line, 32, 140 + index * 34);
  });

  // QR kutusu.
  roundedRect(ctx, 80, 282, 260, 258, 24);
  ctx.fillStyle = colors.card;
  ctx.fill();

  const modules = qrModules(url);
  const qrSize = 176;
  const cell = qrSize / modules.length;
  const qrX = (width - qrSize) / 2;
  const qrY = 300;
  // Modüller tek yol olarak doldurulur: ayrı ayrı çizilen komşu kareler arasında kenar yumuşatma çizgisi kalır.
  ctx.beginPath();
  modules.forEach((row, y) => {
    row.forEach((dark, x) => {
      if (dark) {
        ctx.rect(qrX + x * cell, qrY + y * cell, cell, cell);
      }
    });
  });
  ctx.fillStyle = colors.cover;
  ctx.fill();

  // Adres: kutuya sığmazsa yazı küçülür.
  const address = displayUrl(url);
  ctx.textAlign = 'center';
  ctx.fillStyle = colors.text;
  let size = 16;
  ctx.font = font(700, size);
  while (size > 10 && measure(address) > 236) {
    size -= 1;
    ctx.font = font(700, size);
  }
  ctx.fillText(fitText(measure, address, 236), width / 2, 526);

  ctx.fillStyle = colors.muted;
  ctx.font = font(500, 12);
  ctx.fillText(qrCardHint, width / 2, 557);
}

/** Kartı PNG olarak üretir. */
export async function renderQrCard(
  url: string,
  brandName: string,
  scale = defaultScale,
): Promise<Blob> {
  const family = fontFamily();
  await loadFonts(family, [500, 700, 800]);
  const colors = readQrCardColors();
  return renderPng(width, height, scale, (ctx) => {
    drawQrCard(ctx, { url, brandName, colors, family });
  });
}

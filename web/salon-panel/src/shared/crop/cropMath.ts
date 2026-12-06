/**
 * Kare kırpmanın hesabı (T-159 (7), T-160 (9); ürün sahibi kararı, 6 Ara 2026). Canvas'tan bağımsız saf fonksiyonlar:
 * kırpma penceresi bunlarla resmi konumlar, Kaydet'te kaynak bölgesini ve çıktı boyutunu bunlardan alır.
 *
 * Koordinatlar: çerçeve (kare, kenarı `frame` CSS pikseli) sol üstü (0, 0). Resim `scale` ile (kaynak pikseli başına
 * ekran pikseli) çizilir; sol üstü çerçeveye göre (`x`, `y`).
 */

/** photo: resim çerçeveyi her zaman doldurur. logo: sığdırılabilir, boş alan saydam kalır. */
export type CropMode = 'photo' | 'logo';

export interface CropView {
  scale: number;
  x: number;
  y: number;
}

export interface ImageSize {
  width: number;
  height: number;
}

/** Sunucunun en küçük kenarı (manageUploadStaffPhoto, manageUploadBrandLogo; guvenlik-kvkk.md § Dosya yükleme). */
export const minSourceEdge = 400;
/** Sunucu uzun kenarı zaten 1024'e küçültür; istemci de daha büyüğünü göndermez. */
export const maxOutputEdge = 1024;
/** Çerçevede en az bu kadar kaynak pikseli kalır (en büyük yakınlaştırma). */
const minVisibleSource = 100;

/** Kaplama: resim çerçeveyi iki yönde de doldurur. */
function coverScale(image: ImageSize, frame: number): number {
  return Math.max(frame / image.width, frame / image.height);
}

/** Sığdırma: resmin tamamı çerçeveye girer. */
function containScale(image: ImageSize, frame: number): number {
  return Math.min(frame / image.width, frame / image.height);
}

export function minScale(mode: CropMode, image: ImageSize, frame: number): number {
  return mode === 'photo' ? coverScale(image, frame) : containScale(image, frame);
}

export function maxScale(mode: CropMode, image: ImageSize, frame: number): number {
  return Math.max(minScale(mode, image, frame), coverScale(image, frame), frame / minVisibleSource);
}

/** Bir eksende izinli konum: resim çerçeveden büyükse çerçeveyi örter, küçükse çerçevenin içinde kalır. */
function clampAxis(offset: number, size: number, frame: number): number {
  const low = Math.min(0, frame - size);
  const high = Math.max(0, frame - size);
  return Math.min(high, Math.max(low, offset));
}

export function clampView(
  mode: CropMode,
  view: CropView,
  image: ImageSize,
  frame: number,
): CropView {
  const scale = Math.min(
    maxScale(mode, image, frame),
    Math.max(minScale(mode, image, frame), view.scale),
  );
  return {
    scale,
    x: clampAxis(view.x, image.width * scale, frame),
    y: clampAxis(view.y, image.height * scale, frame),
  };
}

/** Açılış: fotoğraf çerçeveyi doldurur, logo sığdırılır; ikisi de ortalanır. */
export function initialView(mode: CropMode, image: ImageSize, frame: number): CropView {
  const scale = minScale(mode, image, frame);
  return {
    scale,
    x: (frame - image.width * scale) / 2,
    y: (frame - image.height * scale) / 2,
  };
}

/** Sürükleme veya ok tuşu: resmi (dx, dy) ekran pikseli kaydırır. */
export function panView(
  mode: CropMode,
  view: CropView,
  dx: number,
  dy: number,
  image: ImageSize,
  frame: number,
): CropView {
  return clampView(mode, { ...view, x: view.x + dx, y: view.y + dy }, image, frame);
}

/** Yakınlaştırma: çerçevedeki (ax, ay) noktası yerinde kalır (fare tekerleğinde imleç, düğmelerde merkez). */
export function zoomView(
  mode: CropMode,
  view: CropView,
  factor: number,
  image: ImageSize,
  frame: number,
  anchor: { x: number; y: number } = { x: frame / 2, y: frame / 2 },
): CropView {
  const next = clampView(mode, { ...view, scale: view.scale * factor }, image, frame);
  const ratio = next.scale / view.scale;
  return clampView(
    mode,
    {
      scale: next.scale,
      x: anchor.x - (anchor.x - view.x) * ratio,
      y: anchor.y - (anchor.y - view.y) * ratio,
    },
    image,
    frame,
  );
}

export interface CropResult {
  /** Kaynaktan alınan bölge (resmin içinde kalan kısım). */
  source: { x: number; y: number; width: number; height: number };
  /** Kaynaktan alınan piksel kenarı (logoda sığdırma dolgusu sayılmaz). */
  sourceEdge: number;
  /** Kare çıktının kenarı = min(kırpılan kaynak kenarı, 1024); logoda dolgu dahil. */
  outputEdge: number;
  /** Kaynak bölgesinin çıktıdaki yeri. */
  target: { x: number; y: number; width: number; height: number };
  /** Kırpılan kaynak kenarı 400'den küçük: büyütülmez, yüklenmez. */
  tooSmall: boolean;
}

export function cropResult(view: CropView, image: ImageSize, frame: number): CropResult {
  // Çerçevenin kaynak resimdeki karşılığı (logoda resmin dışına taşabilir).
  const frameX = -view.x / view.scale;
  const frameY = -view.y / view.scale;
  const frameSide = frame / view.scale;
  const left = Math.max(0, frameX);
  const top = Math.max(0, frameY);
  const right = Math.min(image.width, frameX + frameSide);
  const bottom = Math.min(image.height, frameY + frameSide);
  const width = Math.max(0, right - left);
  const height = Math.max(0, bottom - top);
  const sourceEdge = Math.max(width, height);
  const outputEdge = Math.max(1, Math.min(Math.round(frameSide), maxOutputEdge));
  const k = outputEdge / frameSide;
  return {
    source: { x: left, y: top, width, height },
    sourceEdge,
    outputEdge,
    target: { x: (left - frameX) * k, y: (top - frameY) * k, width: width * k, height: height * k },
    tooSmall: Math.round(sourceEdge) < minSourceEdge,
  };
}

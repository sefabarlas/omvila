/**
 * Kırpmanın hesabı (kare: T-159 (7), T-160 (9); galeri 4:3: T-165 (4)). Canvas'tan bağımsız saf fonksiyonlar:
 * kırpma penceresi bunlarla resmi konumlar, Kaydet'te kaynak bölgesini ve çıktı boyutunu bunlardan alır.
 *
 * Koordinatlar: çerçeve (`frame`: kare kenarı veya genişlik × yükseklik, CSS pikseli) sol üstü (0, 0). Resim `scale` ile
 * (kaynak pikseli başına ekran pikseli) çizilir; sol üstü çerçeveye göre (`x`, `y`).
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

/** Çerçeve: sayı kare kenarıdır; dikdörtgende genişlik ve yükseklik. */
export type Frame = number | ImageSize;

function box(frame: Frame): ImageSize {
  return typeof frame === 'number' ? { width: frame, height: frame } : frame;
}

/** Sunucunun en küçük kenarı (manageUploadStaffPhoto, manageUploadBrandLogo; guvenlik-kvkk.md § Dosya yükleme). */
export const minSourceEdge = 400;
/** Sunucu uzun kenarı zaten 1024'e küçültür; istemci de daha büyüğünü göndermez. */
export const maxOutputEdge = 1024;
/** Çerçevede en az bu kadar kaynak pikseli kalır (en büyük yakınlaştırma). */
const minVisibleSource = 100;

/** Kaplama: resim çerçeveyi iki yönde de doldurur. */
function coverScale(image: ImageSize, frame: Frame): number {
  const f = box(frame);
  return Math.max(f.width / image.width, f.height / image.height);
}

/** Sığdırma: resmin tamamı çerçeveye girer. */
function containScale(image: ImageSize, frame: Frame): number {
  const f = box(frame);
  return Math.min(f.width / image.width, f.height / image.height);
}

export function minScale(mode: CropMode, image: ImageSize, frame: Frame): number {
  return mode === 'photo' ? coverScale(image, frame) : containScale(image, frame);
}

export function maxScale(mode: CropMode, image: ImageSize, frame: Frame): number {
  const f = box(frame);
  return Math.max(
    minScale(mode, image, frame),
    coverScale(image, frame),
    Math.min(f.width, f.height) / minVisibleSource,
  );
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
  frame: Frame,
): CropView {
  const f = box(frame);
  const scale = Math.min(
    maxScale(mode, image, frame),
    Math.max(minScale(mode, image, frame), view.scale),
  );
  return {
    scale,
    x: clampAxis(view.x, image.width * scale, f.width),
    y: clampAxis(view.y, image.height * scale, f.height),
  };
}

/** Açılış: fotoğraf çerçeveyi doldurur, logo sığdırılır; ikisi de ortalanır. */
export function initialView(mode: CropMode, image: ImageSize, frame: Frame): CropView {
  const f = box(frame);
  const scale = minScale(mode, image, frame);
  return {
    scale,
    x: (f.width - image.width * scale) / 2,
    y: (f.height - image.height * scale) / 2,
  };
}

/** Sürükleme veya ok tuşu: resmi (dx, dy) ekran pikseli kaydırır. */
export function panView(
  mode: CropMode,
  view: CropView,
  dx: number,
  dy: number,
  image: ImageSize,
  frame: Frame,
): CropView {
  return clampView(mode, { ...view, x: view.x + dx, y: view.y + dy }, image, frame);
}

/** Yakınlaştırma: çerçevedeki (ax, ay) noktası yerinde kalır (fare tekerleğinde imleç, düğmelerde merkez). */
export function zoomView(
  mode: CropMode,
  view: CropView,
  factor: number,
  image: ImageSize,
  frame: Frame,
  anchor: { x: number; y: number } = { x: box(frame).width / 2, y: box(frame).height / 2 },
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
  /** Çıktının genişliği = min(kırpılan kaynak genişliği, 1024); logoda dolgu dahil. Karede kenar. */
  outputEdge: number;
  /** Çıktının yüksekliği (çerçeve oranında; karede outputEdge). */
  outputHeight: number;
  /** Kaynak bölgesinin çıktıdaki yeri. */
  target: { x: number; y: number; width: number; height: number };
  /**
   * Kırpılan kaynak 400'den küçük: büyütülmez, yüklenmez. Çerçeve dolunca kısa kenar, logonun dolgulu kırpmasında
   * uzun kenar (dolgu sayılmaz) ölçülür.
   */
  tooSmall: boolean;
}

export function cropResult(view: CropView, image: ImageSize, frame: Frame): CropResult {
  const f = box(frame);
  // Çerçevenin kaynak resimdeki karşılığı (logoda resmin dışına taşabilir).
  const frameX = -view.x / view.scale;
  const frameY = -view.y / view.scale;
  const frameWidth = f.width / view.scale;
  const frameHeight = f.height / view.scale;
  const left = Math.max(0, frameX);
  const top = Math.max(0, frameY);
  const right = Math.min(image.width, frameX + frameWidth);
  const bottom = Math.min(image.height, frameY + frameHeight);
  const width = Math.max(0, right - left);
  const height = Math.max(0, bottom - top);
  const sourceEdge = Math.max(width, height);
  const covered = width >= frameWidth - 0.5 && height >= frameHeight - 0.5;
  const measured = covered ? Math.min(width, height) : sourceEdge;
  const k =
    Math.min(Math.round(Math.max(frameWidth, frameHeight)), maxOutputEdge) /
    Math.max(frameWidth, frameHeight);
  const outputEdge = Math.max(1, Math.round(frameWidth * k));
  const outputHeight = Math.max(1, Math.round(frameHeight * k));
  return {
    source: { x: left, y: top, width, height },
    sourceEdge,
    outputEdge,
    outputHeight,
    target: { x: (left - frameX) * k, y: (top - frameY) * k, width: width * k, height: height * k },
    tooSmall: Math.round(measured) < minSourceEdge,
  };
}

import type { CropMode, CropResult } from './cropMath';

/** Tarayıcının çözdüğü resim ve önizleme adresi; iş bitince `release` çağrılır. */
export interface LoadedImage {
  element: HTMLImageElement;
  url: string;
  width: number;
  height: number;
  release: () => void;
}

/** Seçilen dosyayı çözer; PNG/JPG değilse veya bozuksa hata fırlatır. */
export async function loadImage(file: File): Promise<LoadedImage> {
  const url = URL.createObjectURL(file);
  const element = new Image();
  element.src = url;
  try {
    await element.decode();
  } catch (error) {
    URL.revokeObjectURL(url);
    throw error;
  }

  return {
    element,
    url,
    width: element.naturalWidth,
    height: element.naturalHeight,
    release: () => {
      URL.revokeObjectURL(url);
    },
  };
}

// Fotoğraf her yerde yuvarlak avatar: JPEG yeter. Logo saydam dolgu taşır: PNG.
const outputs: Record<CropMode, { type: string; quality?: number; extension: string }> = {
  photo: { type: 'image/jpeg', quality: 0.9, extension: 'jpg' },
  logo: { type: 'image/png', extension: 'png' },
};

/** Kırpılan bölgeyi canvas'a (çerçeve oranında) çizer ve yüklenecek dosyayı üretir (yeni bağımlılık yok). */
export async function renderCrop(
  image: LoadedImage,
  result: CropResult,
  mode: CropMode,
  name: string,
): Promise<File> {
  const output = outputs[mode];
  const canvas = document.createElement('canvas');
  canvas.width = result.outputEdge;
  canvas.height = result.outputHeight;
  const context = canvas.getContext('2d');
  if (!context) throw new Error('canvas_unavailable');
  context.imageSmoothingQuality = 'high';
  const { source, target } = result;
  context.drawImage(
    image.element,
    source.x,
    source.y,
    source.width,
    source.height,
    target.x,
    target.y,
    target.width,
    target.height,
  );
  const blob = await new Promise<Blob | null>((resolve) => {
    canvas.toBlob(resolve, output.type, output.quality);
  });
  if (!blob) throw new Error('canvas_unavailable');
  return new File([blob], `${name}.${output.extension}`, { type: output.type });
}

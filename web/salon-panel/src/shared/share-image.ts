/**
 * Paylaşım görsellerinin ortak çizim araçları (QR masa kartı, hikâye görseli; bildirim-dagitim/QrKart, Hikaye).
 * Görseller temadan bağımsızdır: koyu temada da açık tema tokenlarıyla çizilir; renkler yalnız semantik tokenlardan.
 */

/**
 * Verilen tokenların açık temadaki değerleri. Tema `data-theme` ile değişir (design-tokens); öznitelik aynı görevde
 * geri konduğu için ekran yeniden boyanmaz.
 */
export function readLightTokens<K extends string>(
  tokens: Record<K, string>,
  root: HTMLElement = document.documentElement,
): Record<K, string> {
  const previous = root.dataset.theme;
  root.dataset.theme = 'light';
  try {
    const style = getComputedStyle(root);
    const entries = Object.entries<string>(tokens).map(([key, token]) => [
      key,
      style.getPropertyValue(`--${token}`).trim(),
    ]);
    return Object.fromEntries(entries) as Record<K, string>;
  } finally {
    if (previous === undefined) {
      delete root.dataset.theme;
    } else {
      root.dataset.theme = previous;
    }
  }
}

export function fontFamily(): string {
  const family = getComputedStyle(document.documentElement)
    .getPropertyValue('--yazi-aile-sans')
    .trim();
  return family === '' ? 'sans-serif' : family;
}

/** Metni verilen genişliğe sığacak satırlara böler (kelime bazında). */
export function wrapText(
  measure: (text: string) => number,
  text: string,
  maxWidth: number,
): string[] {
  const lines: string[] = [];
  let line = '';
  for (const word of text.split(/\s+/).filter(Boolean)) {
    const candidate = line === '' ? word : `${line} ${word}`;
    if (line !== '' && measure(candidate) > maxWidth) {
      lines.push(line);
      line = word;
    } else {
      line = candidate;
    }
  }

  if (line !== '') {
    lines.push(line);
  }

  return lines;
}

/** Sığmayan metni sonuna "…" koyarak kısaltır. */
export function fitText(measure: (text: string) => number, text: string, maxWidth: number): string {
  if (measure(text) <= maxWidth) {
    return text;
  }

  let end = text.length;
  while (end > 1 && measure(`${text.slice(0, end).trimEnd()}…`) > maxWidth) {
    end -= 1;
  }

  return `${text.slice(0, end).trimEnd()}…`;
}

export function roundedRect(
  ctx: CanvasRenderingContext2D,
  x: number,
  y: number,
  w: number,
  h: number,
  radii: number | number[],
) {
  ctx.beginPath();
  ctx.roundRect(x, y, w, h, radii);
}

/** Eğik, köşeleri yuvarlak dekor şekli; (cx, cy) merkez, açı derece. */
export function tiltedShape(
  ctx: CanvasRenderingContext2D,
  shape: { cx: number; cy: number; w: number; h: number; radius: number; angle: number },
  color: string,
) {
  ctx.save();
  ctx.translate(shape.cx, shape.cy);
  ctx.rotate((shape.angle * Math.PI) / 180);
  roundedRect(ctx, -shape.w / 2, -shape.h / 2, shape.w, shape.h, shape.radius);
  ctx.fillStyle = color;
  ctx.fill();
  ctx.restore();
}

/** Yazı tipleri yüklenmeden çizilirse yedek yazı tipi görünür; önce yüklenir. */
export async function loadFonts(family: string, weights: readonly number[]) {
  await Promise.all(
    weights.map((weight) => document.fonts.load(`${String(weight)} 16px ${family}`)),
  );
}

/** Tasarım biriminde çizen işlevi `scale` katı çözünürlükte PNG'ye çevirir. */
export function renderPng(
  size: { width: number; height: number; scale: number },
  draw: (ctx: CanvasRenderingContext2D) => void,
): Promise<Blob> {
  const canvas = document.createElement('canvas');
  canvas.width = size.width * size.scale;
  canvas.height = size.height * size.scale;
  const ctx = canvas.getContext('2d');
  if (!ctx) {
    return Promise.reject(new Error('Canvas desteklenmiyor.'));
  }

  ctx.scale(size.scale, size.scale);
  draw(ctx);
  return new Promise((resolve, reject) => {
    canvas.toBlob((blob) => {
      if (blob) {
        resolve(blob);
      } else {
        reject(new Error('PNG üretilemedi.'));
      }
    }, 'image/png');
  });
}

/** Bağlantı adından dosya adı: ("https://randevu.omvila.com.tr/kuafor-defne", "qr-kart") → "kuafor-defne-qr-kart.png" */
export function shareFileName(url: string, suffix: string): string {
  const slug =
    url
      .replace(/^https?:\/\//, '')
      .split('/')
      .filter(Boolean)
      .pop() ?? 'rezervasyon';
  return `${slug}-${suffix}.png`;
}

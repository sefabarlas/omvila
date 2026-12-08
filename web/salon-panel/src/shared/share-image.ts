/**
 * Paylaşım görsellerinin (QR masa kartı, Hikâye görseli) ortak çizim yardımcıları. Görseller tarayıcıda canvas'a
 * çizilip PNG iner; renkler semantik tokenlardan okunur ve temadan bağımsızdır (koyu temada da açık tema değerleri).
 */

/**
 * Token değerlerini açık temada okur. Tema `data-theme` ile değişir (design-tokens); öznitelik aynı görevde geri
 * konduğu için ekran yeniden boyanmaz.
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

/** Yazı tipleri yüklenmeden çizilirse yedek yazı tipi görünür; önce yüklenir. */
export async function loadFonts(family: string, weights: number[]) {
  await Promise.all(
    weights.map((weight) => document.fonts.load(`${String(weight)} 16px ${family}`)),
  );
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

/** `width × height` birimlik çizimi `scale` katıyla PNG'ye döker. */
export function renderPng(
  width: number,
  height: number,
  scale: number,
  draw: (ctx: CanvasRenderingContext2D) => void,
): Promise<Blob> {
  const canvas = document.createElement('canvas');
  canvas.width = width * scale;
  canvas.height = height * scale;
  const ctx = canvas.getContext('2d');
  if (!ctx) {
    throw new Error('Canvas desteklenmiyor.');
  }

  ctx.scale(scale, scale);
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

/** "https://randevu.omvila.com.tr/kuafor-defne" → "kuafor-defne" */
export function bookingSlug(displayed: string): string {
  return displayed.split('/').filter(Boolean).pop() ?? 'rezervasyon';
}

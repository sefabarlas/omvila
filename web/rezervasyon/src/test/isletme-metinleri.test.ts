import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { describe, expect, it } from 'vitest';

// Kural: dilim-14 kabul kriteri 4, K1: müşterinin gördüğü metinde "salon" geçmez, "işletme" yazılır. Yorumlar, bileşen ve
// sınıf adları ile sözleşmenin `cancelledBy: 'Salon'` değeri kapsam dışıdır.
const src = join(import.meta.dirname, '..');
const salonWord = /(?<![\p{L}\w.\-/])[Ss]alon\p{Ll}*(?![\p{L}\w\-=(:])/u;

function sources(): string[] {
  return readdirSync(src, { recursive: true, encoding: 'utf8' }).filter(
    (path) => /\.tsx?$/.test(path) && !path.includes('.test.') && !path.startsWith('test'),
  );
}

function visibleText(code: string): string {
  return code
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/(^|\s)\/\/.*$/gm, '')
    .replaceAll("'Salon'", '');
}

describe('müşteri metinleri', () => {
  it('"salon" sözü geçmez', () => {
    const files = sources();
    expect(files.length).toBeGreaterThan(20);

    const hits = files.flatMap((path) =>
      visibleText(readFileSync(join(src, path), 'utf8'))
        .split('\n')
        .filter((line) => salonWord.test(line))
        .map((line) => `${path}: ${line.trim()}`),
    );

    expect(hits).toEqual([]);
  });
});

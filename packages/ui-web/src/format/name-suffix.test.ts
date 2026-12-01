import { describe, expect, it } from 'vitest';
import { withAblative, withGenitive } from './name-suffix';

// Kural: docs/standartlar/bildirimler.md § ek uyumu (özel ada sabit "'nin" veya "'den" yazılmaz); mobil karşılığı
// packages/omvila_ui/lib/turkish_suffix.dart withGenitive. Son sözcük sayı veya kısaltmaysa null: çağıran eksiz kurar.
describe('withGenitive', () => {
  it.each([
    ['Defne Kaya', "Defne Kaya'nın"],
    ['Mert Demir', "Mert Demir'in"],
    ['Zeynep Aksoy', "Zeynep Aksoy'un"],
    ['Can Yücel', "Can Yücel'in"],
    ['Selin Öztürk', "Selin Öztürk'ün"],
    ['Alya', "Alya'nın"],
    ['Burcu', "Burcu'nun"],
    ['Ülkü', "Ülkü'nün"],
    ['  Mert Demir ', "Mert Demir'in"],
    ['Işıl', "Işıl'ın"],
    ['Nişantaşı', "Nişantaşı'nın"],
  ])('%s → %s', (name, expected) => {
    expect(withGenitive(name)).toBe(expected);
  });

  it.each(['Salon 2', 'KDV', 'Defne K.', 'Salon OMV', ''])(
    '"%s": ek güvenli değil, null',
    (name) => {
      expect(withGenitive(name)).toBeNull();
    },
  );
});

describe('withAblative', () => {
  it.each([
    ['Kadıköy', "Kadıköy'den"],
    ['Moda Sahil', "Moda Sahil'den"],
    ['Merkez', "Merkez'den"],
    ['Etiler', "Etiler'den"],
    ['Beşiktaş', "Beşiktaş'tan"],
    ['Levent', "Levent'ten"],
    ['Bakırköy', "Bakırköy'den"],
    ['Ataşehir', "Ataşehir'den"],
    ['Göztepe', "Göztepe'den"],
    ['Koru', "Koru'dan"],
    ['Moda', "Moda'dan"],
  ])('%s → %s', (name, expected) => {
    expect(withAblative(name)).toBe(expected);
  });

  it.each(['Şube 3', 'AVM', ''])('"%s": ek güvenli değil, null', (name) => {
    expect(withAblative(name)).toBeNull();
  });

  // Dar ünlüyle biten üç ve daha çok heceli son sözcük iyelikli bileşik ad olabilir ("Nişantaşı'ndan"): güvenli kalıp.
  it.each(['Nişantaşı', 'Bağdat Caddesi', 'Bostancı'])(
    '"%s": bileşik ad olabilir, null',
    (name) => {
      expect(withAblative(name)).toBeNull();
    },
  );
});

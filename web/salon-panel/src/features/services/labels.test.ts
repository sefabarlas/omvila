import { describe, expect, it } from 'vitest';
import { approvalOptions, depositLabel, formatServicePrice, templateTeaser } from './labels';

// Kural: salon-paneli/Hizmetler (fiyat "450 ₺", "1.800 ₺'den"; kapora "Yok", "Her zaman · 300 ₺", "Her zaman · %30"),
// dilim-01 (IBAN yoksa kapora istenemez).
describe('hizmet etiketleri', () => {
  it('fiyat sabit veya en az', () => {
    const price = { amountMinor: 180000, currency: 'TRY' as const };
    expect(
      formatServicePrice({ price: { amountMinor: 45000, currency: 'TRY' }, priceDisplay: 'Fixed' }),
    ).toBe('450\u00a0₺');
    expect(formatServicePrice({ price, priceDisplay: 'StartingFrom' })).toBe("1.800\u00a0₺'den");
  });

  it('kapora', () => {
    expect(depositLabel({ mode: 'Never' }, true)).toBe('Yok');
    expect(depositLabel({ mode: 'Inherit' }, true)).toBe('Genel ayar');
    expect(
      depositLabel({ mode: 'Always', amount: { amountMinor: 30000, currency: 'TRY' } }, true),
    ).toBe('Her zaman · 300\u00a0₺');
    expect(depositLabel({ mode: 'Always', percent: 30 }, true)).toBe('Her zaman · %30');
    expect(depositLabel({ mode: 'Always', percent: 30 }, false)).toBe('Yok');
  });
});

// Kural: salon-paneli/HizmetlerBos "Kesim, fön, boya, röfle… 18 hizmet; fiyatları siz girersiniz." (adlar şablon
// listesinden, ilk dördü); HizmetEkle "Genel ayara uy (onaysız)" (markanın onay ayarı; okunamazsa parantezsiz).
describe('hazır liste ipucu', () => {
  const names = (...list: string[]) => list.map((name) => ({ name }));

  it('ilk dört ad, ilki büyük harfle; devamı varsa üç nokta', () => {
    const rest = Array.from({ length: 14 }, (_, i) => `Hizmet ${String(i + 1)}`);
    expect(templateTeaser(names('Kesim', 'Fön', 'Boya', 'Röfle', ...rest))).toBe(
      'Kesim, fön, boya, röfle… 18 hizmet; fiyatları siz girersiniz.',
    );
  });

  it('bütün adlar sığarsa "ve" ile', () => {
    expect(templateTeaser(names('Saç kesimi', 'Fön', 'Boya'))).toBe(
      'Saç kesimi, fön ve boya: 3 hizmet; fiyatları siz girersiniz.',
    );
  });

  it('tek ad', () => {
    expect(templateTeaser(names('Manikür'))).toBe('Manikür: 1 hizmet; fiyatları siz girersiniz.');
  });
});

describe('onay seçenekleri', () => {
  it('genel ayarın değeri parantezde', () => {
    expect(approvalOptions(false)[0]?.label).toBe('Genel ayara uy (onaysız)');
    expect(approvalOptions(true)[0]?.label).toBe('Genel ayara uy (onaylı)');
    expect(approvalOptions(undefined)[0]?.label).toBe('Genel ayara uy');
    expect(approvalOptions(false).map((o) => o.value)).toEqual(['inherit', 'yes', 'no']);
  });
});

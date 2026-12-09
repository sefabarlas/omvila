import { describe, expect, it } from 'vitest';
import { rebookLine } from './AttentionCard';

// Kural: dilim-07 § Ekranlar (GenelBakis "Burcu Aydın, Seda Yıldız ve 4 kişi daha · olağan aralıklarını geçtiler").
describe('rebookLine', () => {
  it('ilk iki ad ve kalan sayı', () => {
    expect(rebookLine({ total: 6, names: ['Burcu Aydın', 'Seda Yıldız'] })).toBe(
      'Burcu Aydın, Seda Yıldız ve 4 kişi daha · olağan aralıklarını geçtiler',
    );
  });

  it('iki kişi: kalan yok', () => {
    expect(rebookLine({ total: 2, names: ['Burcu Aydın', 'Seda Yıldız'] })).toBe(
      'Burcu Aydın, Seda Yıldız · olağan aralıklarını geçtiler',
    );
  });

  it('tek kişi: tekil', () => {
    expect(rebookLine({ total: 1, names: ['Burcu Aydın'] })).toBe(
      'Burcu Aydın · olağan aralığını geçti',
    );
  });
});

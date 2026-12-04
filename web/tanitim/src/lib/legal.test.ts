import { describe, expect, it } from 'vitest';
import { fillLegalText } from './legal';

describe('fillLegalText', () => {
  const who = { name: 'Deniz Örnek', address: 'Ankara', email: 'a@b.test' };

  it('alanlar metne, e-posta ve site içi bağlantı ayrı parçaya', () => {
    expect(
      fillLegalText('{AD_SOYAD} {GUN} gün. [Fiyatlar](/fiyatlar/) ve {EPOSTA}.', who, {
        GUN: '14',
      }),
    ).toEqual([
      { text: 'Deniz Örnek 14 gün. ' },
      { link: 'Fiyatlar', href: '/fiyatlar/' },
      { text: ' ve ' },
      { email: 'a@b.test' },
      { text: '.' },
    ]);
  });

  it('dış bağlantı biçimi bağlantıya çevrilmez', () => {
    expect(fillLegalText('[x](https://ornek.test)', who)).toEqual([
      { text: '[x](https://ornek.test)' },
    ]);
  });
});

import { describe, expect, it } from 'vitest';
import { withYearSuffix } from './suffix';

describe('withYearSuffix', () => {
  it.each([
    ['20 Kasım 2026', "20 Kasım 2026'dan"],
    ['2027', "2027'den"],
    ['2030', "2030'dan"],
    ['2040', "2040'tan"],
    ['2070', "2070'ten"],
    ['2100', "2100'den"],
    ['3000', "3000'den"],
  ])('%s → %s', (text, expected) => {
    expect(withYearSuffix(text, 'ablative')).toBe(expected);
  });

  it('yılla bitmeyen metin reddedilir', () => {
    expect(() => withYearSuffix('20 Kasım', 'ablative')).toThrow(RangeError);
  });
});

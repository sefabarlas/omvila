import { describe, expect, it } from 'vitest';
import { accusativeCount, possessiveCount } from './turkish';

describe('sayı ekleri', () => {
  it.each([
    [9, "9'u", "9'u"],
    [3, "3'ü", "3'ü"],
    [6, "6'yı", "6'sı"],
    [17, "17'yi", "17'si"],
    [40, "40'ı", "40'ı"],
    [100, "100'ü", "100'ü"],
    [1240, "1.240'ı", "1.240'ı"],
  ])('%i', (n, accusative, possessive) => {
    expect(accusativeCount(n)).toBe(accusative);
    expect(possessiveCount(n)).toBe(possessive);
  });
});

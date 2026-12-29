import { cleanup, render, screen, within } from '@testing-library/react';
import { afterEach, describe, expect, it } from 'vitest';
import { SalonGallery } from './SalonGallery';

// Kural: T-165 (6): galeri salon kartının altında yatay şerit; sıra sunucudaki sıradır; boşsa çizilmez.
afterEach(cleanup);

const photo = (n: number) => ({
  id: `0193a8f0-0000-7000-8000-00000000090${String(n)}`,
  url: `https://api.test/api/v1/public/gallery-photos/0193a1b27c4d7e8f9a0b1c2d3e4f590${String(n)}.jpg`,
});

describe('SalonGallery', () => {
  it('fotoğrafları sırayla, sıra numaralı adlarla gösterir', () => {
    render(<SalonGallery photos={[photo(1), photo(2), photo(3)]} />);
    const section = screen.getByRole('region', { name: 'İşletmenin fotoğrafları' });
    const images = within(section).getAllByRole('img');
    expect(images.map((image) => image.getAttribute('alt'))).toEqual([
      'İşletme fotoğrafı 1 / 3',
      'İşletme fotoğrafı 2 / 3',
      'İşletme fotoğrafı 3 / 3',
    ]);
    expect(images[0]?.getAttribute('src')).toBe(photo(1).url);
    expect(images[2]?.getAttribute('loading')).toBe('lazy');
  });

  it('galeri boşsa hiçbir şey çizmez', () => {
    const { container } = render(<SalonGallery photos={[]} />);
    expect(container.innerHTML).toBe('');
  });
});

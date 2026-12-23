import { describe, expect, it, vi } from 'vitest';
import { pageMetadata } from './metadata';

describe('pageMetadata', () => {
  it('canonical ve paylaşım görseli kanonik kökten', () => {
    vi.stubEnv('NEXT_PUBLIC_SITE_URL', 'https://omvila.example.test');
    const metadata = pageMetadata({ title: 'Başlık', description: 'Açıklama', path: '/fiyatlar/' });
    const url = 'https://omvila.example.test/ekranlar/paylasim.png';
    expect(metadata.alternates?.canonical).toBe('https://omvila.example.test/fiyatlar/');
    expect(metadata.openGraph?.images).toEqual([
      expect.objectContaining({ url, width: 1200, height: 630 }),
    ]);
    expect(metadata.twitter).toMatchObject({ card: 'summary_large_image', images: [url] });
  });
});

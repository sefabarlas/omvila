import type { MetadataRoute } from 'next';
import { siteUrl } from '@/lib/site';

// Statik çıktıda out/sitemap.xml. Yasal sayfalar dahil edilmez (robots.txt onları kapatır). lastModified yazılmaz (derleme saati
// içeriğin değiştiği an değildir).
export const dynamic = 'force-static';

export default function sitemap(): MetadataRoute.Sitemap {
  return ['/', '/kapora/', '/fiyatlar/'].map((path) => ({ url: `${siteUrl()}${path}` }));
}

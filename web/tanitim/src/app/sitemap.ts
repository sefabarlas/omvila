import type { MetadataRoute } from 'next';
import { businessTypeList } from '@/lib/business-types';
import { siteUrl } from '@/lib/site';

// Statik çıktıda out/sitemap.xml. Yasal sayfalar dahil edilmez (robots.txt onları kapatır). lastModified yazılmaz (derleme saati
// içeriğin değiştiği an değildir).
export const dynamic = 'force-static';

export default function sitemap(): MetadataRoute.Sitemap {
  const types = businessTypeList.map((type) => `/${type.slug}/`);
  return ['/', '/kapora/', '/fiyatlar/', ...types].map((path) => ({ url: `${siteUrl()}${path}` }));
}

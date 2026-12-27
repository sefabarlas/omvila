import type { Metadata } from 'next';
import type { BusinessType } from './business-types';
import { guidePath } from './guides';
import type { Guide } from './guides';
import { noIndex, siteUrl } from './site';

const closedRobots: Metadata['robots'] = { index: false, follow: false };

/** Bağlantı önizleme görseli (scripts/paylasim-gorseli.mjs). */
const shareImage = {
  path: '/ekranlar/paylasim.png',
  width: 1200,
  height: 630,
  alt: 'OMVILA: Saatiniz boş kalmasın',
};

/** Sayfa başlığı, açıklaması, canonical ve Open Graph (web/tanitim/AGENTS.md § SEO). */
export function pageMetadata(input: {
  title: string;
  description: string;
  path: string;
  /** Yer tutucu sayfalar arama motoruna girmez. */
  index?: boolean;
}): Metadata {
  const url = `${siteUrl()}${input.path}`;
  const image = `${siteUrl()}${shareImage.path}`;
  const closed = noIndex() || input.index === false;
  return {
    title: input.title,
    description: input.description,
    alternates: { canonical: url },
    openGraph: {
      type: 'website',
      locale: 'tr_TR',
      siteName: 'OMVILA',
      title: input.title,
      description: input.description,
      url,
      images: [
        { url: image, width: shareImage.width, height: shareImage.height, alt: shareImage.alt },
      ],
    },
    twitter: {
      card: 'summary_large_image',
      title: input.title,
      description: input.description,
      images: [image],
    },
    ...(closed ? { robots: closedRobots } : {}),
  };
}

export function businessTypeMetadata(type: BusinessType) {
  return pageMetadata({
    title: type.metaTitle,
    description: type.metaDescription,
    path: `/${type.slug}/`,
  });
}

export function guideMetadata(guide: Guide) {
  return pageMetadata({
    title: guide.metaTitle,
    description: guide.metaDescription,
    path: guidePath(guide),
  });
}

import type { components } from '@omvila/api-client-ts';
import { formatDate } from '@omvila/ui-web/format';
import { cache } from 'react';
import { createApi } from './api';

export type PublicPrivacyNotice = components['schemas']['PublicPrivacyNotice'];

export type PrivacyNoticeResult =
  | { kind: 'found'; notice: PublicPrivacyNotice }
  | { kind: 'moved'; slug: string }
  | { kind: 'notFound' };

const slugPattern = /^[a-z0-9-]{3,60}$/;

/** `Location: /api/v1/public/brands/{yeni}/privacy-notice` başlığından yeni bağlantı adı. */
function slugFromLocation(location: string | null): string | undefined {
  const parts = location?.split('?')[0]?.split('/').filter(Boolean) ?? [];
  const slug = parts.at(-1) === 'privacy-notice' ? parts.at(-2) : undefined;
  return slug && slugPattern.test(slug) ? slug : undefined;
}

/** Salonun aydınlatma metni (publicGetPrivacyNotice); eski bağlantı adı 301, bilinmeyen ad 404. */
export const loadPrivacyNotice = cache(async (slug: string): Promise<PrivacyNoticeResult> => {
  if (!slugPattern.test(slug)) return { kind: 'notFound' };

  const { data, response } = await createApi().GET(
    '/api/v1/public/brands/{brandSlug}/privacy-notice',
    {
      params: { path: { brandSlug: slug } },
      redirect: 'manual',
      cache: 'no-store',
    },
  );

  if (response.status === 301 || response.status === 308) {
    const moved = slugFromLocation(response.headers.get('Location'));
    return moved ? { kind: 'moved', slug: moved } : { kind: 'notFound' };
  }
  if (response.status === 404) return { kind: 'notFound' };
  if (!response.ok || !data) throw new Error(`publicGetPrivacyNotice ${String(response.status)}`);
  return { kind: 'found', notice: data };
});

/** "3 Aralık 2026". */
export function updatedOnText(localDate: string): string {
  return `${formatDate(localDate, 'dayMonth')} ${localDate.slice(0, 4)}`;
}

/** Düz metin: paragraflar boş satırla ayrılır. */
export function paragraphs(text: string): string[] {
  return text
    .split(/\n\s*\n/)
    .map((p) => p.trim())
    .filter((p) => p.length > 0);
}

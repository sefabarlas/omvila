import { jsonLdText } from '@/lib/structured-data';

/** Sayfaya görünmeyen yapılandırılmış veri ekler (lib/structured-data.ts). React betik içeriğini kaçırmadan yazar. */
export function JsonLd({ data }: { data: object }) {
  return <script type="application/ld+json">{jsonLdText(data)}</script>;
}

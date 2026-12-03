import { fillLegalText } from '@/lib/legal';
import { kvkk } from '@/lib/kvkk';
import { pageMetadata } from '@/lib/metadata';
import { LegalDocument } from '../_belge/LegalDocument';

export const metadata = pageMetadata({
  title: `${kvkk.title} · OMVILA`,
  description:
    'OMVILA hangi kişisel verilerinizi, neden ve nasıl işler; haklarınız ve başvuru yolu.',
  path: '/yasal/kvkk/',
});

/** KVKK aydınlatma metni (Kvkk.png, KvkkMobil.png). İçerik content/kvkk.json, veri sorumlusu ortamdan. */
export default function KvkkPage() {
  return <LegalDocument content={kvkk} fill={(text) => fillLegalText(text)} />;
}

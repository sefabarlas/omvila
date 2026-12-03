import { pageMetadata } from '@/lib/metadata';
import { fillTermsText, terms } from '@/lib/terms';
import { LegalDocument } from '../_belge/LegalDocument';

export const metadata = pageMetadata({
  title: `${terms.title} · OMVILA`,
  description:
    'OMVILA’yı işletmeniz için veya randevu almak için kullanırken geçerli kurallar: abonelik, kapora, veriler ve sorumluluk.',
  path: '/yasal/kullanim-kosullari/',
});

/** Kullanım koşulları (KullanimKosullari.png, KullanimKosullariMobil.png). İçerik content/kullanim-kosullari.json. */
export default function TermsPage() {
  return <LegalDocument content={terms} fill={(text) => fillTermsText(text)} />;
}

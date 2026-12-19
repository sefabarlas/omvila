import { dataProcessing, fillDataProcessingText } from '@/lib/data-processing';
import { pageMetadata } from '@/lib/metadata';
import { LegalDocument } from '../_belge/LegalDocument';

export const metadata = pageMetadata({
  title: `${dataProcessing.title} · OMVILA`,
  description:
    'OMVILA’nın salonların müşteri verilerini salon adına nasıl işlediği: alt işleyenler, yurt dışına aktarım, güvenlik ve ihlal bildirimi.',
  path: '/yasal/veri-isleme-eki/',
});

/**
 * Veri işleme eki (VeriIslemeEki.png, VeriIslemeEkiMobil.png): kullanım koşullarının parçası, KVKK md. 12.
 * İçerik content/veri-isleme-eki.json; KVKK ve kullanım koşullarıyla aynı düzen.
 */
export default function DataProcessingPage() {
  return <LegalDocument content={dataProcessing} fill={(text) => fillDataProcessingText(text)} />;
}

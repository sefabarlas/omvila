import { accountDeletion, fillAccountDeletionText } from '@/lib/account-deletion';
import { pageMetadata } from '@/lib/metadata';
import { LegalDocument } from '../_belge/LegalDocument';

export const metadata = pageMetadata({
  title: `${accountDeletion.title} · OMVILA`,
  description:
    'OMVILA ve OMVILA İşletme hesabınızı nasıl silersiniz; neler silinir, neler ne kadar saklanır.',
  path: '/yasal/hesap-silme/',
});

/**
 * Hesap silme (HesapSilme.png, HesapSilmeMobil.png): Google Play Veri güvenliği formundaki hesap silme bağlantısı.
 * İçerik content/hesap-silme.json; KVKK ve kullanım koşullarıyla aynı düzen.
 */
export default function AccountDeletionPage() {
  return <LegalDocument content={accountDeletion} fill={(text) => fillAccountDeletionText(text)} />;
}

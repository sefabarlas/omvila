import Link from 'next/link';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideTable } from '@/components/guide/GuideTable';
import { MessageExample } from '@/components/guide/MessageExample';
import { guidePath, guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.refunds;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'sure',
    title: 'Müşteri ne zaman vazgeçebilir',
    body: (
      <>
        <p>Süre, paketi nasıl sattığınıza göre değişir:</p>
        <GuideTable
          label="Satış biçimine göre cayma süresi"
          head={['Satış', 'Cayma süresi', 'Dikkat']}
          rows={[
            ['Salonda, peşin', 'Genel bir cayma süresi yok', 'Öteki haklar sürer'],
            [
              'Telefonla veya internetten',
              '14 gün',
              'Süre dolmadan müşterinin onayıyla seansa başlandıysa cayma hakkı kalkar',
            ],
            [
              'Müşterinin evinde veya iş yerinde',
              '14 gün',
              'Yetki belgesi ve yazılı sözleşme gerekir, bu sürede ödeme alınmaz',
            ],
            [
              'Taksidi salon yapıyorsa',
              '7 gün',
              'Yazılı sözleşme gerekir; müşterinin onayıyla seansa başlandıysa cayma hakkı kalkar',
            ],
          ]}
        />
        <p>
          Cayma süresi geçse de paket sonuna kadar bağlayıcı olmayabilir. Düzenli aralıklarla
          kullanılan uzun süreli paketler abonelik sayılırsa müşteri sözleşmeyi feshedebilir ve
          kalan tutarın 15 gün içinde iadesini isteyebilir. Seans paketinin abonelik olup olmadığı
          her durumda açık değildir; büyük tutarlı paketlerde hukukçuya danışın.
        </p>
      </>
    ),
  },
  {
    id: 'hesap',
    title: 'İade nasıl hesaplanır',
    body: (
      <>
        <p>
          Örnek: 8 seanslık paket 6.000 TL’ye satıldı, müşteri 3 seans kullandı. Tek seansın liste
          fiyatı 1.000 TL.
        </p>
        <GuideTable
          label="Örnek iade hesabı"
          head={['Hesap', 'Kullanılan 3 seans', 'İade']}
          rows={[
            ['Paket fiyatından: 6.000 ÷ 8 = 750 TL', '2.250\u00a0TL', '3.750\u00a0TL'],
            ['Liste fiyatından: 1.000 TL', '3.000\u00a0TL', '3.000\u00a0TL'],
          ]}
        />
        <p>
          Biz paket fiyatından hesaplamayı öneririz: müşteri de aynı bölmeyi yapıp aynı sonucu
          bulur. Liste fiyatını kullanmak istiyorsanız bunu ve tek seans fiyatını satıştan önce
          yazılı bildirin; bildirseniz de itiraz edilebilir.
        </p>
      </>
    ),
  },
  {
    id: 'kural',
    title: 'İade kuralı örneği',
    body: (
      <>
        <p>Metni paket satış formuna ekleyin, bir kopyasını müşteriye verin.</p>
        <MessageExample
          title="İade kuralı"
          text="Paketi bitirmeden bırakırsanız kullandığınız seansların paket fiyatına düşen payını ayırır, kalan tutarı 14 gün içinde iade ederiz. Seansları biz veremezsek kullanmadığınız seansların bedelini tam olarak iade ederiz. Kanundan doğan haklarınız saklıdır."
        />
        <p>
          Formda paketin adı, toplam seans, tek seans fiyatı, geçerlilik tarihi ve gelinmeyen
          seansın ne olacağı da yazsın. Hazır form için{' '}
          <Link href={guidePath(guides.sessions)}>müşteri ve seans takip şablonuna</Link> bakın.
        </p>
      </>
    ),
  },
  {
    id: 'durumlar',
    title: 'Hangi durumda ne yapmalı',
    body: (
      <GuideTable
        label="Duruma göre önerilen yol"
        head={['Durum', 'Önerilen yol']}
        rows={[
          [
            'Müşteri vazgeçti',
            'Cayma süresini kontrol edin, süre geçtiyse yazılı kuralınıza göre kalanı iade edin.',
          ],
          [
            'Müşteri taşındı veya uzun süre gelemeyecek',
            'Paketi dondurmayı veya başkasına devretmeyi önerin; istemezse kalanı iade edin.',
          ],
          [
            'Hizmet söz verdiğiniz gibi değildi',
            'Seansı ücretsiz yenileyin veya bedeli indirin. Seçim müşterinindir, iade de isteyebilir.',
          ],
          ['Salon kapanıyor', 'Kullanılmayan seansların bedelini iade edin.'],
          [
            'Salon devrediliyor',
            'Kalan paketleri devir sözleşmesine yazın ve müşterilere bildirin.',
          ],
          [
            'Paketin süresi doldu',
            'Süre dolunca hakkın yanacağını yazmış olsanız da itiraz gelebilir. Kısa bir ek süre tanımak çoğu tartışmayı bitirir.',
          ],
        ]}
      />
    ),
  },
  {
    id: 'iade',
    title: 'İadeyi yaparken',
    body: (
      <>
        <ol>
          <li>Kullanılan seansları tarihleriyle birlikte müşteriye gösterin.</li>
          <li>Hesabı yazılı gönderin.</li>
          <li>Tutarı müşterinin kendi hesabına havale edin, açıklamaya paketin adını yazın.</li>
          <li>Dekontu ve hesabı paketin kaydıyla birlikte saklayın.</li>
        </ol>
        <MessageExample
          title="İade bilgisi mesajı"
          text="Kuaför Defne: 8 seanslık paketinizde 3 seans kullanıldı. Kalan 5 seansın bedeli 3.750 TL bugün hesabınıza gönderildi."
        />
      </>
    ),
  },
  {
    id: 'heyet',
    title: 'Anlaşamazsanız',
    body: (
      <p>
        Müşteri, yaşadığı yerdeki veya işlemin yapıldığı yerdeki tüketici hakem heyetine
        başvurabilir; e-Devlet’ten de başvurulur. 2027’de 237.000 TL’nin altındaki uyuşmazlıklarda
        önce heyete gidilir. Heyet sizden belge ister: imzalı form, seans kaydı ve ödeme dekontu
        burada işe yarar.
      </p>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: '“Paket iadesi yoktur” yazabilir miyim?',
    answer:
      'Yazmanız müşterinin yasal cayma, fesih ve ayıplı hizmet haklarını kaldırmaz. Müşteriyle ayrıca konuşulmadan konan ve onun aleyhine dengesizlik yaratan şart geçersiz sayılır.',
  },
  {
    question: 'Hediye seans iadeye girer mi?',
    answer:
      'Satarken yazdıysanız kuralınıza göre davranın. Yazmadıysanız paketi toplam seans sayısına bölmek anlaşılır bir yoldur.',
  },
  {
    question: 'Müşteri hiç gelmedi, yine de iade istiyor. Ne yapmalıyım?',
    answer:
      'Önce satışın nasıl yapıldığına ve cayma süresine bakın. Süre geçmişse yazılı kuralınızı uygulayın; hiç seans kullanılmadıysa ayıracağınız seans bedeli de yoktur.',
  },
];

/** RehberPaketIptal.png. Dayanakları ve hukukçu teyidi: H-11. */
export default function PackageRefundPage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'Kaç seans kullanıldığı tartışılmasın',
        text: 'OMVILA paketteki her seansı randevusuyla birlikte kaydeder. Müşteri de kalan seansını kendi uygulamasında görür. İade ettiğinizde tutarı siz girersiniz, kayıt kasada kalır.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      sources={{
        links: [
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=6502&MevzuatTur=1&MevzuatTertip=5',
            label:
              '6502 sayılı Tüketicinin Korunması Hakkında Kanun, madde 5, 13-15, 17, 18, 47, 48, 52 ve 68',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=20237&MevzuatTur=7&MevzuatTertip=5',
            label: 'Mesafeli Sözleşmeler Yönetmeliği, madde 9 ve 15',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=20480&MevzuatTur=7&MevzuatTertip=5',
            label: 'Abonelik Sözleşmeleri Yönetmeliği, madde 22-25',
          },
          {
            href: 'https://www.resmigazete.gov.tr/eskiler/2026/12/20261225-8.htm',
            label: 'Tüketici hakem heyeti 2027 parasal sınırı (Resmî Gazete, 25.12.2026)',
          },
        ],
        note: 'Bu yazı genel bilgi verir, hukuki danışmanlık yerine geçmez.',
      }}
      questions={questions}
    />
  );
}

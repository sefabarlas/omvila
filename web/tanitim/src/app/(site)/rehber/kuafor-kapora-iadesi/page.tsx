import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import styles from '@/components/guide/guide.module.css';
import { GuideTable } from '@/components/guide/GuideTable';
import { MessageExample } from '@/components/guide/MessageExample';
import { Screenshot } from '@/components/Screenshot';
import { guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.deposit;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'kanun',
    title: 'Kanun ne diyor',
    body: (
      <>
        <p>Türk Borçlar Kanunu iki ayrı parayı tanımlar:</p>
        <ul>
          <li>
            <strong>Bağlanma parası (madde 177):</strong> Sözleşme yapılırken verilen para,
            sözleşmenin kurulduğunun kanıtı sayılır. Aksi kararlaştırılmadıkça toplam ücretten
            düşülür.
          </li>
          <li>
            <strong>Cayma parası (madde 178):</strong> Ayrıca kararlaştırılması gerekir. O zaman
            müşteri vazgeçerse verdiğini bırakır; salon vazgeçerse aldığının iki katını geri verir.
          </li>
        </ul>
        <p>
          Yani “kapora yanar” demek için bunu önceden konuşmuş olmanız gerekir. Randevu telefonla
          veya internetten alındıysa tüketicinin 14 günlük cayma hakkı da gündeme gelebilir; bu hak
          her hizmette aynı işlemez. Anlaşmazlıkta müşteri tüketici hakem heyetine başvurabilir.
        </p>
      </>
    ),
  },
  {
    id: 'durumlar',
    title: 'Hangi durumda ne yapmalı',
    body: (
      <GuideTable
        label="Duruma göre kapora"
        head={['Durum', 'Önerilen yol']}
        rows={[
          [
            'Salon iptal etti',
            'Kaporanın tamamını aynı gün iade edin ya da müşteri isterse yeni randevusuna sayın.',
          ],
          [
            'Müşteri erken haber verdi',
            'İade edin veya yeni randevusuna sayın. Saati başkasına verecek zamanınız vardır.',
          ],
          ['Müşteri son anda iptal etti', 'Baştan yazdığınız kurala göre davranın.'],
          [
            'Müşteri gelmedi',
            'Baştan yazdığınız kurala göre davranın; bir sonraki randevuda yine kapora isteyin.',
          ],
          ['Hizmet verildi', 'Kaporayı toplam ücretten düşün.'],
        ]}
      />
    ),
  },
  {
    id: 'kural',
    title: 'Kapora kuralı örneği',
    body: (
      <>
        <p>
          Kısa ve iki tarafı da bağlayan bir metin yeterlidir. Müşteri ödemeden önce görmelidir;
          randevu sayfanıza, profilinize ve mesajınıza aynı metni koyun.
        </p>
        <MessageExample
          title="Kural metni"
          text="Randevunuzu 24 saat öncesine kadar iptal ederseniz kaporanız iade edilir. Daha geç iptalde veya randevuya gelmediğinizde kapora iade edilmez. Randevuyu biz iptal edersek kaporanın tamamını iade ederiz."
        />
        <p>
          24 saat bir örnektir. Uzun işlemlerde süreyi artırabilir, kısa hizmetlerde
          azaltabilirsiniz.
        </p>
      </>
    ),
  },
  {
    id: 'istemek',
    title: 'Kapora nasıl istenir',
    body: (
      <>
        <ol>
          <li>
            <strong>Kimden isteyeceğinizi seçin.</strong> Herkesten istemek zorunda değilsiniz: daha
            önce gelmeyenlerden ya da balyaj, gelin saçı gibi uzun işlemlerden istemek çoğu salona
            yeter.
          </li>
          <li>
            <strong>Tutarı belirleyin.</strong> Müşteriyi kaçırmayacak, saatin değerini hatırlatacak
            kadar olsun. Sabit tutar yazmak, yüzde hesaplatmaktan daha anlaşılırdır.
          </li>
          <li>
            <strong>Süre verin.</strong> “Bugün 18:00’e kadar” gibi net bir saat yazın. Gelmezse
            saati başkasına verin.
          </li>
          <li>
            <strong>Açıklama yazdırın.</strong> Havale açıklamasına randevu tarihini veya bir kod
            yazdırırsanız hangi paranın kimden geldiği karışmaz.
          </li>
          <li>
            <strong>Alındığını bildirin.</strong> Para gelince “kaporanız alındı” mesajı gönderin;
            bu mesaj iki taraf için de kayıttır.
          </li>
        </ol>
        <MessageExample
          title="Kapora isteme mesajı"
          text="Kuaför Defne: Sal 12 Oca 10:00 balyaj için 500 TL kaporayı bugün 18:00’e kadar gönderin. 24 saat öncesine kadar iptalde iade edilir."
        />
      </>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Müşteri gelmezse kapora yanar mı?',
    answer:
      'Bunu müşteri ödemeden önce yazılı olarak kararlaştırdıysanız kuralınızı uygularsınız. Kararlaştırmadıysanız kapora kendiliğinden cayma parası sayılmaz ve müşteri iade isteyebilir.',
  },
  {
    question: 'Kapora ile depozito aynı şey mi?',
    answer:
      'Salonlarda aynı anlamda kullanılır. Önemli olan ad değil, hangi durumda iade edileceğini baştan yazmanızdır.',
  },
  {
    question: 'Kaporayı ne kadar sürede iade etmeliyim?',
    answer:
      'İade gerekiyorsa bekletmeyin; aynı gün, paranın geldiği hesaba gönderin ve dekontu saklayın.',
  },
];

/** RehberKapora.png. Mevzuat bölümünün dayanağı ve hukukçu teyidi: H-09. */
export default function DepositGuidePage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'Kapora takibini OMVILA’da yapın',
        text: 'Müşteri tutarı, IBAN’ınızı, açıklama kodunu ve kalan süreyi tek sayfada görür, havaleyi doğrudan size yapar. Süresinde gelmezse randevu iptal olur, saat bekleyene teklif edilir. OMVILA ödemeye aracılık etmez, komisyon almaz.',
        link: { href: '/kapora/', label: 'Kaporanın nasıl çalıştığını görün' },
        shot: (
          <Screenshot
            kind="deposit"
            alt="Salon panelinde havale bekleyen randevu ve Kapora geldi butonu"
            className={styles.productShot}
          />
        ),
      }}
      sources={{
        links: [
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=6098&MevzuatTur=1&MevzuatTertip=5',
            label: '6098 sayılı Türk Borçlar Kanunu, madde 177 ve 178',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=20237&MevzuatTur=7&MevzuatTertip=5',
            label: 'Mesafeli Sözleşmeler Yönetmeliği, madde 9 ve 15',
          },
        ],
        note: 'Bu yazı genel bilgi verir, hukuki danışmanlık yerine geçmez.',
      }}
      questions={questions}
    />
  );
}

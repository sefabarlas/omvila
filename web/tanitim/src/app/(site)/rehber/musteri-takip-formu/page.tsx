import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideDownload } from '@/components/guide/GuideDownload';
import { GuideTable } from '@/components/guide/GuideTable';
import { guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.sessions;

export const metadata = guideMetadata(guide);

// Anlatılan sayfa, sütun ve durumlar scripts/seans-takip.py'nin ürettiği dosyayla aynıdır.
const content: GuideSection[] = [
  {
    id: 'alanlar',
    title: 'Formda hangi bilgiler olmalı',
    body: (
      <>
        <GuideTable
          label="Seans takip formundaki bilgiler"
          head={['Bölüm', 'Yazılacaklar', 'Ne işe yarar']}
          rows={[
            ['Müşteri', 'Ad, soyad ilk harfi, telefon', 'Doğru kişiyi bulmak'],
            [
              'Paket',
              'Paket adı, toplam seans, satış ve geçerlilik tarihi',
              'Hakkın ne olduğunu göstermek',
            ],
            ['Ödeme', 'Paket ücreti, ödenen, kalan', 'Taksitli satışta borcu izlemek'],
            [
              'Seans',
              'Tarih, yapan personel, durum, müşteri imzası',
              'Kaç seans yapıldığını göstermek',
            ],
          ]}
        />
        <p>
          İmza sütununu atlamayın. “Bu seansı almadım” tartışması çıktığında iki tarafın da
          bakabileceği bir kayıt olur.
        </p>
      </>
    ),
  },
  {
    id: 'ornek',
    title: 'Doldurulmuş örnek',
    body: (
      <>
        <GuideTable
          label="Örnek paket takibi"
          head={['Paket', 'Müşteri', 'Toplam', 'Yapılan', 'Kalan', 'Kalan ödeme']}
          rows={[
            ['P-001', 'Nil S.', '8', '3', '5', '1.500 TL'],
            ['P-002', 'Ece K.', '6', '6', '0', '0 TL'],
            ['P-003', 'Deniz A.', '10', '1', '9', '4.000 TL'],
          ]}
        />
        <p>Her pakete bir numara verin. Aynı müşteri ikinci paketi aldığında seanslar karışmaz.</p>
      </>
    ),
  },
  {
    id: 'kullanim',
    title: 'Excel şablonu nasıl kullanılır',
    body: (
      <ol>
        <li>
          <strong>Paketler</strong> sayfasına satılan her paket için bir satır açın: paket numarası,
          müşteri, toplam seans, ücret.
        </li>
        <li>
          Her seansta <strong>Seanslar</strong> sayfasına tarihi, paket numarasını ve personeli
          yazın, durumu listeden seçin.
        </li>
        <li>
          Yapılan seans, kalan seans ve kalan ödeme <strong>Paketler</strong> sayfasında
          kendiliğinden hesaplanır. Son seansı kalan ve süresi dolan paketler renklenir.
        </li>
        <li>
          Kâğıtla çalışıyorsanız <strong>Form</strong> sayfasını yazdırın; tek yaprakta bir
          müşterinin 12 seansı ve imza yeri vardır.
        </li>
      </ol>
    ),
  },
  {
    id: 'kural',
    title: 'Paket satarken baştan konuşulacaklar',
    body: (
      <>
        <p>
          Formu imzalatırken şu dört soruyu yanıtlamış olun. Yanıtları formun altına yazın, bir
          kopyasını müşteriye verin.
        </p>
        <ul>
          <li>Paket hangi tarihe kadar kullanılır?</li>
          <li>Müşteri seansa gelmezse seans düşer mi?</li>
          <li>Seans en geç ne zaman ertelenebilir?</li>
          <li>Paket başkasına devredilebilir mi?</li>
        </ul>
      </>
    ),
  },
  {
    id: 'veri',
    title: 'Forma yazılmayacaklar',
    body: (
      <>
        <p>
          Ad, telefon ve seans tarihi kişisel veridir; işiniz için gereken kadarını yazın. Hastalık,
          alerji, hamilelik, ilaç gibi sağlık bilgilerini bu forma yazmayın. Şablonda bu yüzden
          serbest not alanı yoktur.
        </p>
        <p>
          Doldurulmuş formları kilitli dolapta, Excel dosyasını parolayla saklayın. Başka müşterinin
          görebileceği yerde bırakmayın.
        </p>
      </>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Şablon ücretli mi?',
    answer: 'Hayır. İndirmek için üyelik veya e-posta istenmez.',
  },
  {
    question: 'Formu yazdırabilir miyim?',
    answer: 'Evet. Form sayfası A4 kâğıda tek yaprak çıkacak biçimde ayarlıdır.',
  },
  {
    question: 'Müşteri gelmediğinde seansı düşmeli miyim?',
    answer:
      'Bunu paketi satarken ne kararlaştırdığınıza göre yapın. Şablon yalnız “Yapıldı” yazan seansları sayar; düşürmeyi seçerseniz durumu “Gelmedi, düştü” yapın, o da sayılır.',
  },
];

/** RehberTakip.png. */
export default function SessionFormPage() {
  return (
    <GuideArticle
      guide={guide}
      intro={
        <GuideDownload
          title="Müşteri ve seans takip şablonu"
          file="/rehber/omvila-seans-takip.xlsx"
        />
      }
      content={content}
      product={{
        title: 'Kalan seansı OMVILA saysın',
        text: 'Paketi satarken seans sayısını bir kez girersiniz. Paketle alınan randevu bir seans düşer, randevu iptal olunca seans geri döner. Kalan seans müşteri kartında durur, defter karıştırmazsınız.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      questions={questions}
    />
  );
}

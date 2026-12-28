import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideDownload } from '@/components/guide/GuideDownload';
import { GuideTable } from '@/components/guide/GuideTable';
import { guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.prices;

export const metadata = guideMetadata(guide);

// Anlatılan sayfa ve başlıklar scripts/fiyat-listesi.py'nin ürettiği dosyayla aynıdır.
const content: GuideSection[] = [
  {
    id: 'yazim',
    title: 'Hizmet adını net yazın',
    body: (
      <>
        <p>
          Müşteri listeden sizin kastettiğinizden başka bir şey anlarsa tartışma kasada çıkar.
          Hizmetin neyi kapsadığını satırın içine yazın.
        </p>
        <GuideTable
          label="Belirsiz ve net hizmet adları"
          head={['Belirsiz', 'Net']}
          rows={[
            ['Kesim', 'Saç kesimi, yıkama dâhil'],
            ['Boya', 'Dip boya, 3 cm’ye kadar'],
            ['Fön', 'Fön, omuz hizasına kadar / Fön, uzun saç'],
            ['Balyaj, …’den başlar', 'Balyaj, kısa saç / Balyaj, uzun saç'],
            ['Bakım', 'Keratin bakımı, fön dâhil'],
          ]}
        />
        <p>
          “Başlayan fiyat” yazmak zorundaysanız fiyatı neyin artırdığını yanına ekleyin ve işleme
          başlamadan önce tutarı söyleyin.
        </p>
      </>
    ),
  },
  {
    id: 'basliklar',
    title: 'Hazır hizmet başlıkları',
    body: (
      <>
        <GuideTable
          label="İşletmeye göre hizmet başlıkları"
          head={['İşletme', 'Listeye konabilecek hizmetler']}
          rows={[
            [
              'Kuaför',
              'Saç kesimi, fön, dip boya, tüm boya, röfle, balyaj, keratin bakımı, topuz, gelin saçı',
            ],
            [
              'Berber',
              'Saç kesimi, sakal tıraşı, saç ve sakal, çocuk kesimi, saç yıkama, cilt bakımı',
            ],
            [
              'Güzellik salonu',
              'Manikür, pedikür, kalıcı oje, kaş alma, kirpik lifting, cilt bakımı, ağda',
            ],
          ]}
        />
        <p>Bu başlıklar şablonda hazırdır. Sunmadığınız hizmetin satırını silin.</p>
      </>
    ),
  },
  {
    id: 'hesap',
    title: 'Fiyatı neye göre belirlersiniz',
    body: (
      <>
        <ol>
          <li>
            <strong>Bir saatin giderini bulun.</strong> Kira, personel, elektrik ve diğer aylık
            giderleri toplayın, ay içinde müşteriye ayırabildiğiniz saate bölün.
          </li>
          <li>
            <strong>Hizmetin süresiyle çarpın.</strong> 45 dakikalık işlem, bir saatlik giderin
            dörtte üçüdür.
          </li>
          <li>
            <strong>Malzemeyi ekleyin.</strong> Boya, oksidan, tek kullanımlık ürünler.
          </li>
          <li>
            <strong>Kârınızı ve vergiyi ekleyin.</strong> Çıkan tutarı çevrenizdeki fiyatlarla
            karşılaştırın.
          </li>
        </ol>
        <p>
          Örnek: Aylık gideri 120.000 TL olan ve 200 saat çalışan bir koltuğun saati 600 TL’dir. 45
          dakikalık kesimin gideri 450 TL eder; malzeme, kâr ve vergi bunun üstüne gelir. Rakamlar
          yalnız hesabı göstermek içindir.
        </p>
      </>
    ),
  },
  {
    id: 'kullanim',
    title: 'Excel şablonu nasıl kullanılır',
    body: (
      <ol>
        <li>
          <strong>Hizmetler</strong> sayfasında hizmet, süre ve fiyat sütunlarını doldurun.
        </li>
        <li>
          <strong>Liste</strong> sayfasına işletme adınızı ve fiyatların başladığı tarihi yazın;
          hizmetler başlıklarına göre kendiliğinden sıralanır.
        </li>
        <li>Liste sayfasını A4 yazdırın ya da PDF olarak kaydedip profilinize koyun.</li>
      </ol>
    ),
  },
  {
    id: 'degisince',
    title: 'Fiyat değişince',
    body: (
      <ul>
        <li>Listenin üstündeki tarihi yenileyin, eski çıktıyı kaldırın.</li>
        <li>
          Salondaki liste, internet sayfanız ve sosyal medya profiliniz aynı fiyatı göstersin.
        </li>
        <li>
          Önceden alınmış randevularda eski fiyatı uygulayın ya da farkı randevudan önce bildirin.
        </li>
      </ul>
    ),
  },
  {
    // Fiyat Etiketi Yönetmeliği md. 5 ve 8; anlamı değişirse hukukçuya yeniden sorulur (H-10).
    id: 'asmak',
    title: 'Fiyat listesi asmak zorunlu mu',
    body: (
      <>
        <p>
          Evet. Fiyat Etiketi Yönetmeliği hizmet veren işyerlerini de kapsar. Liste, işyerinde
          müşterinin görüp okuyabileceği yerde durmalıdır. Kapı önüne ve masalara liste koyma kuralı
          ise yeme içme işletmeleri içindir.
        </p>
        <p>Yönetmeliğe göre hizmet listesinde üç bilgi bulunur:</p>
        <ul>
          <li>Hizmetin ayırıcı özelliği</li>
          <li>Tüm vergiler dâhil fiyatı</li>
          <li>Bu fiyatın uygulanmaya başladığı tarih</li>
        </ul>
        <p>
          Listedeki fiyatın dışında başka bir ad altında ücret alıyorsanız onu da listeye yazmanız
          gerekir.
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
    question: 'Fiyatları internet sayfama da koymalı mıyım?',
    answer:
      'Koymanızı öneririz. Fiyatı gören müşteri telefonla sormadan karar verir. Sayfadaki ve salondaki fiyatın aynı olmasına dikkat edin.',
  },
  {
    question: 'Şablondaki fiyatlar güncel mi?',
    answer:
      'Şablonda fiyat yoktur. Fiyat ilden ile, salondan salona değiştiği için o sütunu siz doldurursunuz.',
  },
];

/** RehberFiyat.png. */
export default function PriceListPage() {
  return (
    <GuideArticle
      guide={guide}
      intro={
        <GuideDownload
          title="Kuaför ve berber fiyat listesi şablonu"
          file="/rehber/omvila-fiyat-listesi.xlsx"
        />
      }
      content={content}
      product={{
        title: 'Fiyat listeniz randevu sayfanızda da dursun',
        text: 'Hizmeti, süresini ve fiyatını OMVILA’ya bir kez girersiniz. Müşteri randevu alırken aynı fiyatı görür, takvim süreyi kendisi ayırır. Fiyatı değiştirdiğinizde sayfa da değişir.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      sources={{
        links: [
          {
            href: 'https://www.resmigazete.gov.tr/eskiler/2014/06/20140628-2.htm',
            label: 'Fiyat Etiketi Yönetmeliği, madde 5 (Resmî Gazete, 28.06.2014)',
          },
          {
            href: 'https://www.resmigazete.gov.tr/eskiler/2025/10/20251011-6.htm',
            label: 'Yönetmelik değişikliği, madde 8 (Resmî Gazete, 11.10.2025)',
          },
        ],
        note: 'Bu yazı genel bilgi verir, hukuki danışmanlık yerine geçmez.',
      }}
      questions={questions}
    />
  );
}

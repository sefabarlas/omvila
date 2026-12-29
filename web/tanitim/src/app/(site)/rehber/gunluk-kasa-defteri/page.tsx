import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideDownload } from '@/components/guide/GuideDownload';
import { GuideTable } from '@/components/guide/GuideTable';
import { guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.cashBook;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'sutunlar',
    title: 'Kasa defterine ne yazılır',
    body: (
      <>
        <GuideTable
          label="Örnek kasa defteri"
          head={['Tarih', 'Kalem', 'Yöntem', 'Giriş', 'Çıkış']}
          rows={[
            ['04.01', 'Hizmet: saç kesimi', 'Nakit', '600 TL', ''],
            ['04.01', 'Hizmet: dip boya ve fön', 'Kart', '1.800 TL', ''],
            ['04.01', 'Kapora', 'Havale', '500 TL', ''],
            ['04.01', 'Hizmet: sakal tıraşı', 'Nakit', '300 TL', ''],
            ['04.01', 'Malzeme: havlu', 'Nakit', '', '250 TL'],
          ]}
        />
        <p>
          İşlemi olduğu anda yazın. Akşam akıldan yazılan defterde en çok küçük nakit çıkışlar
          unutulur. Müşterinin adını yazmanız gerekmez.
        </p>
      </>
    ),
  },
  {
    id: 'sayim',
    title: 'Gün sonu nasıl sayılır',
    body: (
      <>
        <ol>
          <li>
            Kasadaki nakdi sayın. Deftere bakmadan sayarsanız gözünüz beklediğiniz rakama takılmaz.
          </li>
          <li>Olması gereken tutarı bulun: devir + nakit giriş − nakit çıkış.</li>
          <li>İki tutarı karşılaştırın, fark varsa nedenini aynı akşam yazın.</li>
          <li>Saydığınız nakdi ertesi güne devredin.</li>
        </ol>
        <GuideTable
          label="Gün sonu sayımı örneği"
          head={['Örnek', 'Tutar']}
          rows={[
            ['Dünden devir', '1.000 TL'],
            ['Nakit giriş', '900 TL'],
            ['Nakit çıkış', '250 TL'],
            ['Kasada olması gereken', '1.650 TL'],
            ['Sayılan', '1.600 TL'],
            ['Fark', '−50 TL'],
          ]}
        />
        <p>
          Kartla ve havaleyle gelen para kasada durmaz. Bunları nakde katmayın; kart toplamını POS
          cihazının gün sonu raporuyla, havaleyi banka hesabınızla karşılaştırın.
        </p>
      </>
    ),
  },
  {
    id: 'fark',
    title: 'Kasa tutmazsa',
    body: (
      <>
        <ul>
          <li>
            <strong>Nakit eksikse:</strong> Yazılmamış alışverişe, verilen avansa ve bahşişe bakın.
          </li>
          <li>
            <strong>Nakit fazlaysa:</strong> Yazılmamış bir satış veya eksik verilmiş para üstü
            olabilir.
          </li>
          <li>
            <strong>Kart tutmuyorsa:</strong> Nakit alınıp kart yazılan ya da tersi bir satır
            arayın. Biri eksik, öteki aynı tutarda fazla çıkar.
          </li>
        </ul>
        <p>
          Farkı kapatmak için tutar uydurmayın. Olduğu gibi yazın; aynı fark tekrar ediyorsa nedeni
          ancak böyle görünür.
        </p>
      </>
    ),
  },
  {
    id: 'kullanim',
    title: 'Excel şablonu nasıl kullanılır',
    body: (
      <>
        <ol>
          <li>
            <strong>Kasa</strong> sayfasında her işlem için bir satır açın. Kalemi ve yöntemi
            listeden seçin, tutarı Giriş veya Çıkış sütununa yazın.
          </li>
          <li>
            Akşam <strong>Gün sonu</strong> sayfasına tarihi ve saydığınız nakdi yazın. Olması
            gereken tutar ve fark hesaplanır.
          </li>
          <li>
            İlk günün devrini siz girersiniz. Sonraki günlerde devir, bir önceki satırdan
            kendiliğinden gelir.
          </li>
          <li>
            <strong>Ay özeti</strong> sayfasında gelir, gider ve kalan aylara göre toplanır.
          </li>
        </ol>
        <p>
          Tutarı yanlış sütuna yazarsanız satır kırmızı olur. Bankaya yatırdığınız ve kendiniz için
          aldığınız para gider sayılmaz, özetin altında ayrı durur.
        </p>
      </>
    ),
  },
  {
    id: 'duzen',
    title: 'Düzeni koruyan alışkanlıklar',
    body: (
      <ul>
        <li>Kasada her sabah aynı miktarda bozuk para bırakın, üstünü bankaya yatırın.</li>
        <li>Kendiniz için aldığınız parayı da yazın.</li>
        <li>Paket satışını satıldığı gün bir kez yazın; her seansta yeniden gelir yazmayın.</li>
        <li>Kasayı her gün aynı kişi, aynı saatte saysın.</li>
      </ul>
    ),
  },
  {
    id: 'resmi',
    title: 'Resmî defterin yerine geçer mi',
    body: (
      <p>
        Hayır. Bu dosya kendi takibiniz içindir. Fiş ve fatura kesmeye devam edersiniz; hangi resmî
        defteri tutacağınızı vergi türünüz belirler, mali müşavirinize sorun.
      </p>
    ),
  },
];

const questions: FaqItem[] = [
  { question: 'Şablon ücretli mi?', answer: 'Hayır. İndirmek için üyelik veya e-posta istenmez.' },
  {
    question: 'Kaporayı hangi gün yazmalıyım?',
    answer:
      'Paranın geldiği gün. Randevu günü yalnız kalan tutarı yazın; ikisini birden o güne yazarsanız gelir iki kez görünür.',
  },
  {
    question: 'Google E-Tablolar’da açılır mı?',
    answer: 'Evet. Dosyayı Google Drive’a yükleyip E-Tablolar ile açabilirsiniz.',
  },
];

/** RehberKasa.png. Dosyayı scripts/kasa-defteri.py üretir; anlatılan sayfa, sütun ve uyarılar dosyadakiyle aynıdır. */
export default function CashBookPage() {
  return (
    <GuideArticle
      guide={guide}
      intro={
        <GuideDownload
          title="Günlük kasa defteri şablonu"
          file="/rehber/omvila-kasa-defteri.xlsx"
        />
      }
      content={content}
      product={{
        title: 'Günü OMVILA’da kapatın',
        text: 'Randevuyu tamamlarken ödemenin nakit, kart veya havale olduğunu seçersiniz; toplamlar Kasa ekranında oluşur. Akşam saydığınız nakdi yazınca fark görünür. Giderlerinizi bu şablonda tutmayı sürdürebilirsiniz.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      questions={questions}
    />
  );
}

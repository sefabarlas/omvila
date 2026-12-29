import Link from 'next/link';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideTable } from '@/components/guide/GuideTable';
import { MessageExample } from '@/components/guide/MessageExample';
import { guidePath, guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.reviews;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'baglanti',
    title: 'Yorum bağlantısı ve QR kodu nasıl alınır',
    body: (
      <>
        <ol>
          <li>Bilgisayarda, işletmeyi yöneten Google hesabıyla İşletme Profilinizi açın.</li>
          <li>
            <strong>Yorumları oku</strong> seçeneğine, ardından{' '}
            <strong>Daha fazla yorum alın</strong> simgesine basın.
          </li>
          <li>
            <strong>Kopyala</strong> ile bağlantıyı alın.
          </li>
          <li>
            QR kodu için koda sağ tıklayıp resmi kaydedin. Kod telefonda değil, bilgisayarda
            oluşturulur.
          </li>
        </ol>
        <p>
          QR kodu yazdırıp kasanın yanına ve aynanın kenarına koyun. Altına tek cümle yeter:
          “Deneyiminizi Google’da yazın.”
        </p>
      </>
    ),
  },
  {
    id: 'mesaj',
    title: 'Yorum isteme mesajı örnekleri',
    body: (
      <>
        <p>
          En iyi an işlemin bittiği andır; önce sözle isteyin. Mesajı aynı gün gönderin, sonuna
          kendi bağlantınızı ekleyin.
        </p>
        <MessageExample
          title="Kısa"
          text="Kuaför Defne: Bugün bizi tercih ettiğiniz için teşekkürler. Deneyiminizi Google’da yazar mısınız?"
        />
        <MessageExample
          title="Hizmeti anarak"
          text="Kuaför Defne: Bugünkü boya işleminiz nasıldı? Düşüncenizi Google’da paylaşırsanız seviniriz."
        />
        <MessageExample
          title="Kasada söylemek için"
          text="Bizi Google’da değerlendirebilirsiniz, kod burada. İyi kötü ne düşünüyorsanız yazın, hepsini okuyoruz."
        />
        <p>
          Yorum isteği tanıtım sayılabilir. Kampanya izni almadığınız müşteriden sözle veya QR
          koduyla isteyin; izin kuralları{' '}
          <Link href={guidePath(guides.campaigns)}>kampanya mesajı yazısında</Link>. Aynı kişiye
          ikinci kez hatırlatma göndermeyin.
        </p>
      </>
    ),
  },
  {
    id: 'yasak',
    title: 'Yapmamanız gerekenler',
    body: (
      <>
        <GuideTable
          label="Yorum isterken yapılmaması gerekenler"
          head={['Yapmayın', 'Neden']}
          rows={[
            [
              'Yoruma indirim, hediye veya çekiliş hakkı vermek',
              'Google sahte etkileşim sayar, yorumu kaldırır',
            ],
            ['“Beş yıldız verin” demek', 'Puanı yönlendirmek yasaktır'],
            ['Yalnız memnun müşteriden istemek', 'Google olumsuz yorumu engellemeyi yasaklar'],
            ['Çalışana, akrabaya yorum yazdırmak', 'Çıkar ilişkisi olan yorum sayılır'],
            ['Yorum satın almak', 'Google kuralına da reklam mevzuatına da aykırıdır'],
            ['Çalışana yorum kotası koymak', 'Google bunu açıkça yasaklar'],
          ]}
        />
        <p>
          Kurala uymayan profil bir süre yeni yorum alamayabilir, var olan yorumları gizlenebilir ve
          profilde uyarı görünebilir.
        </p>
      </>
    ),
  },
  {
    id: 'cevap',
    title: 'Yorumlara nasıl cevap verilir',
    body: (
      <>
        <p>
          Profilinizde <strong>Yorumları oku</strong>, sonra <strong>Yanıtla</strong> seçin. Cevabı
          yalnız o müşteri değil, sizi araştıran herkes okur.
        </p>
        <MessageExample
          title="İyi yoruma"
          text="Güzel sözleriniz için teşekkür ederiz. Ekibimize de ilettik, yeniden görüşmek isteriz."
        />
        <MessageExample
          title="Kötü yoruma"
          text="Beklediğiniz için üzgünüz. O gün randevular arasında yeterli süre bırakmamışız. Konuşup telafi etmek isteriz, bize salon numarasından ulaşabilirsiniz."
        />
        <MessageExample
          title="Tanımadığınız kişiye"
          text="Kayıtlarımızda bu ziyareti bulamadık. Tarihi bize yazarsanız inceleyip size dönelim."
        />
        <p>
          Cevapta müşterinin aldığı hizmeti, telefonunu, sağlığıyla ilgili bir bilgiyi veya randevu
          geçmişini yazmayın. Tartışmayı orada sürdürmeyin.
        </p>
      </>
    ),
  },
  {
    id: 'bildir',
    title: 'Haksız yorumu kaldırtmak',
    body: (
      <p>
        Beğenmediğiniz yorum kaldırılmaz. Küfür, spam veya işletmenizle ilgisi olmayan içerik gibi
        kural dışı bir yorum varsa yanındaki <strong>Bildir</strong> simgesine basıp nedeni seçin.
        İnceleme genellikle birkaç gün sürer; ret gelirse bir kez itiraz edebilirsiniz.
      </p>
    ),
  },
  {
    id: 'reklam',
    title: 'Yorumu reklamda kullanmak',
    body: (
      <>
        <p>
          Google yorumunun ekran görüntüsünü reklama veya kampanya paylaşımına koymayın. Yönetmelik,
          hizmeti gerçekten aldığı doğrulanmayan kişinin değerlendirmesinin reklamda kullanılmasını
          yasaklar; Google bu doğrulamayı yapmaz.
        </p>
        <p>
          Kendi sitenizde yorum yayımlıyorsanız yalnız hizmeti alanlardan toplayın. Olumlu olumsuz
          ayırmadan en az bir yıl yayında tutun ve yayın kurallarınızı aynı yerde gösterin.
        </p>
        <p>
          Diyetisyen gibi sağlık mesleklerinde kural daha sıkıdır:{' '}
          <Link href={guidePath(guides.openDietitian)}>
            danışan yorumu reklam amacıyla paylaşılamaz
          </Link>
          .
        </p>
      </>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Yorum yapana indirim verebilir miyim?',
    answer:
      'Hayır. Yorumun iyi veya kötü olması fark etmez; karşılığında verilen her menfaat Google kuralına aykırıdır.',
  },
  {
    question: 'Kötü yorumu silebilir miyim?',
    answer:
      'Siz silemezsiniz. Kurala aykırıysa bildirirsiniz, değilse kısa ve sakin bir cevap yazmak en iyisidir.',
  },
  {
    question: 'Müşterinin yorumunu paylaşımımda kullanabilir miyim?',
    answer:
      'Google’daki yorumu reklamda kullanmayın. Hizmet aldığını kendi kaydınızla doğruladığınız müşterinin sözünü, iznini alarak ve değiştirmeden kullanın.',
  },
];

/** RehberYorum.png. Dayanakları ve hukukçu teyidi: H-14. */
export default function GoogleReviewsPage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'Değerlendirmeyi yalnız gelen müşteri yazsın',
        text: 'Randevu tamamlanınca OMVILA uygulaması olan müşteriye değerlendirme daveti gider; her randevu bir kez değerlendirilir. Düşük puanlar panelde önce görünür, oradan yanıtlarsınız. Bu değerlendirmeler OMVILA’dadır, Google’a aktarılmaz.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      sources={{
        links: [
          {
            href: 'https://support.google.com/business/answer/16816815?hl=tr',
            label: 'Google İşletme Profili Yardım: yorum bağlantısı veya QR kodu oluşturma',
          },
          {
            href: 'https://support.google.com/contributionpolicy/answer/7400114?hl=tr',
            label: 'Google: yasaklanmış ve kısıtlanmış içerik',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=20435&MevzuatTur=7&MevzuatTertip=5',
            label:
              'Ticari Reklam ve Haksız Ticari Uygulamalar Yönetmeliği, madde 28/B (1 Temmuz 2026 değişikliğiyle)',
          },
        ],
        note: 'Bu yazı genel bilgi verir, hukuki danışmanlık yerine geçmez.',
      }}
      questions={questions}
    />
  );
}

import Link from 'next/link';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideTable } from '@/components/guide/GuideTable';
import { MessageExample } from '@/components/guide/MessageExample';
import { guidePath, guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.campaigns;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'hangi',
    title: 'Hangi mesaj için izin gerekir',
    body: (
      <>
        <GuideTable
          label="Mesaja göre izin"
          head={['Mesaj', 'İzin']}
          rows={[
            ['Randevu onayı, hatırlatma, iptal', 'Gerekmez; içinde tanıtım olmamalı'],
            ['Kapora veya ödeme hatırlatması', 'Gerekmez; içinde tanıtım olmamalı'],
            ['İndirim ve kampanya', 'Gerekir'],
            ['Doğum günü ve bayram kutlaması', 'Gerekir'],
            ['“Sizi özledik”, yeni hizmet duyurusu', 'Gerekir'],
          ]}
        />
        <p>
          Randevu hatırlatmasının sonuna indirim eklerseniz mesajın tamamı kampanya mesajına döner.
          İkisini ayrı gönderin; randevu için{' '}
          <Link href={guidePath(guides.messages)}>hazır mesajları</Link> kullanabilirsiniz.
        </p>
      </>
    ),
  },
  {
    id: 'izin',
    title: 'İzin nasıl alınır',
    body: (
      <>
        <p>
          İzin ıslak imzalı formla, elektronik ortamda veya İYS üzerinden alınır. Salonda en basit
          yol kısa bir formdur:
        </p>
        <MessageExample
          title="İzin metni"
          text="Ticari elektronik ileti: Kuaför Defne’nin kampanya ve duyurularını telefonuma mesajla göndermesini kabul ediyorum. Bu izni istediğim zaman ücretsiz geri alabilirim. Ad soyad, telefon, tarih, imza."
        />
        <ul>
          <li>Kutuyu önceden işaretlemeyin; müşteri kendisi işaretlesin.</li>
          <li>İzni hizmetin şartı yapmayın. İzin vermeyen müşteri de aynı hizmeti alır.</li>
          <li>İzin istemek için kampanya mesajı göndermeyin; bu da yasaktır.</li>
          <li>
            İzni elektronik aldıysanız 24 saat içinde müşteriye bildirin ve vazgeçme yolunu
            gösterin.
          </li>
          <li>Kaydı saklayın. Şikâyet olursa izni aldığınızı siz ispatlarsınız.</li>
        </ul>
      </>
    ),
  },
  {
    id: 'kod',
    title: 'Kasada kodla izin alırken',
    body: (
      <p>
        Kişisel Verileri Koruma Kurulu 2025’te telefona gelen kodla izin alınması için kural koydu.
        Kodu istemeden önce ne işe yaradığını söyleyin; üyelik, veri izni ve kampanya iznini tek
        kodda birleştirmeyin. Kod vermeyen müşteriye de hizmet verileceği açık olsun.
      </p>
    ),
  },
  {
    id: 'iys',
    title: 'İYS kaydı nasıl yapılır',
    body: (
      <>
        <ol>
          <li>
            Şirketseniz veya MERSİS kaydınız varsa iys.org.tr üzerinden e-Devlet ya da e-imzayla
            başvurun.
          </li>
          <li>
            MERSİS kaydınız yoksa İYS’nin istediği belgeleri e-postayla gönderin; güncel liste
            başvuru sayfasındadır.
          </li>
          <li>Hesap açılınca izinleri tek tek girin veya dosyayla yükleyin.</li>
          <li>
            Yeni izinleri ve vazgeçenleri üç iş günü içinde işleyin. İYS’ye kaydedilmeyen izin
            geçersizdir.
          </li>
        </ol>
        <p>
          Web üzerinden elle kullanım ücretsizdir. SMS firmanız kayıtsız işletmenin kampanya
          mesajını göndermez.
        </p>
      </>
    ),
  },
  {
    id: 'icerik',
    title: 'Kampanya mesajında ne yazmalı',
    body: (
      <>
        <ul>
          <li>
            Esnafsanız adınız, soyadınız ve vergi kimlik numaranız; tacirseniz MERSİS numaranız
          </li>
          <li>Size ulaşılacak bir telefon numarası veya e-posta adresi</li>
          <li>İndirimin ne olduğu ve hangi tarihe kadar sürdüğü</li>
          <li>Mesajı reddetmenin ücretsiz yolu</li>
        </ul>
        <MessageExample
          title="Kampanya mesajı"
          text="Kuaför Defne: 31 Ocak’a kadar balyajda %20 indirim. Bilgi 0532 000 00 00. Defne Kaya VKN 0000000000. Ret için RET yazıp 0000’a gönderin."
        />
        <p>
          Sıfırların yerine kendi bilgilerinizi yazın. Ret numarasını SMS firmanız veya İYS sağlar.
        </p>
      </>
    ),
  },
  {
    id: 'ret',
    title: 'Müşteri istemediğinde',
    body: (
      <>
        <p>
          Müşteri neden göstermeden vazgeçebilir. Üç iş günü içinde kampanya mesajını durdurun ve
          durumu İYS’ye işleyin. Randevu mesajları bundan etkilenmez.
        </p>
        <p>
          İzinsiz mesajın idari para cezası vardır ve tutar her yıl artar. Aynı mesajı bir defada
          birçok kişiye izinsiz göndermek cezayı on katına kadar çıkarabilir.
        </p>
      </>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Yalnız randevu hatırlatması gönderiyorum, İYS’ye kaydolmalı mıyım?',
    answer:
      'Mesajlarınızda tanıtım yoksa bunlar kampanya mesajı değildir ve İYS kontrolü gerekmez. Bir kez bile kampanya gönderecekseniz önce kaydolun.',
  },
  {
    question: 'Küçük bir salonum, muaf mıyım?',
    answer:
      'Yönetmelikte küçük işletme için muafiyet yoktur. Kampanya mesajı gönderen esnaf da kaydolur.',
  },
  {
    question: 'Telefonunu veren müşteri izin vermiş sayılır mı?',
    answer:
      'Hayır. Numarayı randevu için almak kampanya izni değildir; izni ayrıca ve açıkça almanız gerekir.',
  },
];

/** RehberIys.png. Dayanakları ve hukukçu teyidi: H-11. */
export default function CampaignMessagePage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'Randevu mesajlarınız kampanyadan ayrı dursun',
        text: 'OMVILA yalnız randevu ve kapora bilgisini gönderir, bu mesajlara reklam eklemez. Onay, hatırlatma ve iptal bilgisi kendiliğinden gider.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      sources={{
        links: [
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=20914&MevzuatTur=7&MevzuatTertip=5',
            label: 'Ticari İletişim ve Ticari Elektronik İletiler Hakkında Yönetmelik, madde 5-10',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=6563&MevzuatTur=1&MevzuatTertip=5',
            label: '6563 sayılı Elektronik Ticaretin Düzenlenmesi Hakkında Kanun, madde 6-8 ve 12',
          },
          {
            href: 'https://www.resmigazete.gov.tr/eskiler/2025/06/20250626-7.pdf',
            label:
              'Kişisel Verileri Koruma Kurulu, 10.06.2025 tarihli ve 2025/1072 sayılı ilke kararı',
          },
          {
            href: 'https://iys.org.tr/hizmet-saglayici/basvuru/nasil-yapilir',
            label: 'İleti Yönetim Sistemi başvuru sayfası',
          },
        ],
        note: 'Bu yazı genel bilgi verir, hukuki danışmanlık yerine geçmez.',
      }}
      questions={questions}
    />
  );
}

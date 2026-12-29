import Link from 'next/link';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideTable } from '@/components/guide/GuideTable';
import { guidePath, guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.openMassage;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'tur',
    title: 'Önce ne açacağınızı netleştirin',
    body: (
      <>
        <GuideTable
          label="İşyeri türüne göre kurallar"
          head={['Açacağınız yer', 'Hangi kurallara bakılır']}
          rows={[
            ['Masaj salonu', 'Ruhsat yönetmeliğinin masaj salonu bölümü'],
            [
              'Hamam veya sauna',
              'Aynı yönetmeliğin hamam ve sauna bölümü; yapı kullanma izin belgesi de istenir',
            ],
            ['Masajla birlikte hamam, sauna', 'Her bölümün şartı ayrı ayrı aranır'],
            [
              'Güzellik salonunda masaj',
              'Bağımsız masaj hizmeti verilemez; cilt ve vücut bakımının parçası olan masaj yapılır',
            ],
          ]}
        />
        <p>
          Ruhsat yönetmeliğinde “spa” adında ayrı bir işyeri türü yoktur; yaptığınız işlere göre
          değerlendirilir.
        </p>
        <p>
          <strong>Büyük spa için yeni kural:</strong> 4 Temmuz 2026’da yürürlüğe giren Esenlik
          Hizmetleri Yönetmeliği sauna, buhar odası ve yumuşak doku uygulamalarını da sayar. Bu
          kapsamdaki yerler il sağlık müdürlüğünden ruhsat alır ve hekim mesul müdür ister; oteller
          ve spor kulüpleri dışında en az 300 metrekare alan aranır. Sizin yerinizin buna girip
          girmediğini kira sözleşmesinden önce il sağlık müdürlüğüne yazılı sorun.
        </p>
      </>
    ),
  },
  {
    id: 'belge',
    title: 'Kimde hangi belge olmalı',
    body: (
      <>
        <GuideTable
          label="Aranan belgeler"
          head={['Kişi', 'Aranan belge']}
          rows={[
            [
              'Sorumlu müdür',
              '520 saatlik genel masaj eğitimi diploması ile birlikte ustalık belgesi, ya da bu konuda ön lisans veya lisans diploması',
            ],
            [
              'Masajı yapan',
              'Kalfalık belgesi, ya da 520 saatlik masaj eğitimi diploması veya kurs bitirme belgesi',
            ],
            ['Belgesi yurt dışından olan', 'Türkiye’de denkliği kabul edilmiş belge'],
          ]}
        />
        <p>
          Sorumlu müdür yalnız bir salonda görev alır, aynı salonda masaj da yapabilir. Yönetmelik
          işyeri açarken ayrıca ustalık belgesi veya ilgili alanda diploma arar; elinizde yalnız
          kurs belgesi varsa yeterli olup olmadığını belediyeye sorun.
        </p>
        <p>
          Yabancı çalışan için çalışma izni gerekir. Turizm belgeli tesisler gibi sayılı yerler
          dışında masör için yapılan başvuru kabul edilmez.
        </p>
      </>
    ),
  },
  {
    id: 'sartlar',
    title: 'Salonda aranan şartlar',
    body: (
      <>
        <GuideTable
          label="Salonda aranan şartlar"
          head={['Bölüm', 'Şart']}
          rows={[
            ['Bekleme salonu', 'En az 15 m², içinde karşılama bölümü'],
            [
              'Uygulama odası',
              'En az 6 m²; her birinde sıcak su, duş kabini, tuvalet ve saç kurutma makinesi',
            ],
            [
              'Öteki bölümler',
              'Soyunma odası, dinlenme odası, personel odası, atık ve sterilizasyon birimleri',
            ],
            ['Tuvalet', 'Kadın ve erkek için ayrı, aynalı ve lavabolu'],
            [
              'Zemin, duvar, hava',
              'Kolay temizlenen zemin, boyalı veya kaplı duvar, klima veya kalorifer, yeterli havalandırma',
            ],
            [
              'Duvara asılacaklar',
              'Çalışanların belgeleri, ruhsat belgeleri, esnaf odasından onaylı ücret tarifesi; her birimin kapısında adı',
            ],
          ]}
        />
        <p>
          Her odada duş ve tuvalet istendiği için tesisat en büyük gider kalemi olabilir. Yeri
          tutmadan önce binanın su ve gider hattına bir ustayla bakın.
        </p>
      </>
    ),
  },
  {
    id: 'ruhsat',
    title: 'Ruhsat nasıl alınır',
    body: (
      <>
        <ol>
          <li>Yerin tapudaki niteliğini ve bina yönetim planını kontrol edin.</li>
          <li>Salonu şartlara uygun hâle getirin; başvuru hazır işyeri için yapılır.</li>
          <li>
            İlçe belediyesine başvuru ve beyan formunu verin. Belediye sınırı dışında başvuru il
            özel idaresine yapılır.
          </li>
          <li>
            Beyanınız uygunsa ruhsat aynı gün verilir, belediye bir ay içinde kontrole gelebilir.
          </li>
        </ol>
        <p>
          Caddeye doğrudan bağlantısı olmayan han ve çarşılarda itfaiye raporu istenir. Belediyeniz
          başka görüş de isteyebilir, listeyi baştan yazılı alın. Vergi, sicil ve SGK adımlarının
          süreleri <Link href={guidePath(guides.openHair)}>kuaför salonu açma yazısındaki</Link>{' '}
          tabloyla aynıdır.
        </p>
        <p>Ruhsatsız açılan işyeri kapatılır.</p>
      </>
    ),
  },
  {
    id: 'yasak',
    title: 'Yapılamayanlar',
    body: (
      <>
        <ul>
          <li>Tedavi amaçlı masaj teknikleri</li>
          <li>İğneyle yapılan veya hekim yetkisindeki işlemler; hekim çalışsa bile</li>
          <li>İlaç önermek, hastalığın tedavisi için tavsiye vermek</li>
          <li>18 yaşından küçük birini çalıştırmak veya ona hizmet vermek</li>
          <li>Kanıtlanmamış etki vaat eden reklam</li>
        </ul>
        <p>
          Hizmet adlarını buna göre yazın. “Bel fıtığına çözüm” veya “ağrı tedavisi” yerine “sırt
          masajı, 50 dakika” yazmak hem doğru hem anlaşılırdır.
        </p>
      </>
    ),
  },
  {
    id: 'atlanan',
    title: 'En çok atlananlar',
    body: (
      <ul>
        <li>
          <strong>Hijyen belgesi:</strong> Salonda çalışan herkes, siz de çalışıyorsanız siz de, en
          az 8 saatlik hijyen eğitimi belgesi almalısınız.
        </li>
        <li>
          <strong>Kimlik bildirimi:</strong> İşe başlayanı ve ayrılanı en geç üç gün içinde polise
          veya jandarmaya bildirin. Bu, SGK bildiriminden ayrıdır.
        </li>
        <li>
          <strong>Sağlık kontrolü:</strong> Sorumlu müdür, çalışanların bulaşıcı hastalık
          muayenesini düzenli yaptırır.
        </li>
        <li>
          <strong>İş güvenliği:</strong> Masaj salonu tehlikeli sınıftadır. Çalışanınız varsa iş
          güvenliği uzmanı ve işyeri hekimi hizmeti gerekir.
        </li>
        <li>
          <strong>Müşteri bilgisi:</strong> Hastalık, hamilelik, ilaç gibi sağlık bilgilerini
          randevu listesine veya mesajlara yazmayın.
        </li>
      </ul>
    ),
  },
  {
    id: 'ilkgun',
    title: 'İlk müşteriden önce',
    body: (
      <p>
        Her masajın süresine hazırlık ve oda temizliği için ara ekleyin; 50 dakikalık hizmet
        takvimde bir saat yer tutar. Randevuyu ilk günden tek yerde tutun. Çok seanslı paket
        satacaksanız <Link href={guidePath(guides.refunds)}>iade kuralını</Link> satıştan önce
        yazın.
      </p>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Masör belgem yok, masaj salonu açabilir miyim?',
    answer:
      'Belge şartlarını taşıyan bir sorumlu müdür ve belgeli çalışanlarla açabilirsiniz. Müdür ayrılırsa yerine aynı şartları taşıyan birini bulmanız gerekir.',
  },
  {
    question: 'Evde masaj hizmeti verebilir miyim?',
    answer:
      'Müşteri kabul ettiğiniz yer için ruhsat gerekir ve her uygulama odasında duş, tuvalet gibi şartlar aranır. Çoğu ev bu şartları karşılamaz; başlamadan önce belediyeye sorun.',
  },
  {
    question: 'Medikal masaj yapabilir miyim?',
    answer:
      'Hayır. Masaj salonunda tedavi amaçlı masaj yapılamaz. Hastalık söz konusuysa müşteriyi hekime yönlendirin.',
  },
];

/** RehberMasaj.png. Dayanakları ve hukukçu teyidi: H-14. */
export default function OpenMassageSalonPage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'Seansların arasına nefes payı koyun',
        text: 'Hizmetin süresini ve sonrasındaki hazırlık payını OMVILA’ya bir kez girersiniz, takvim ikisini birlikte ayırır. Müşteri yalnız gerçekten boş olan saati görür; paketinin kalan seansı kartında durur.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      sources={{
        links: [
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=20059207&MevzuatTur=21&MevzuatTertip=5',
            label:
              'İşyeri Açma ve Çalışma Ruhsatlarına İlişkin Yönetmelik, madde 5, 6, 12, 13, ek madde 2, Ek-1/J, K ve L',
          },
          {
            href: 'https://www.resmigazete.gov.tr/eskiler/2026/07/20260704-8.htm',
            label: 'Esenlik Hizmetleri Yönetmeliği (Resmî Gazete, 04.07.2026)',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=18552&MevzuatTur=7&MevzuatTertip=5',
            label: 'Hijyen Eğitimi Yönetmeliği, madde 2, 5 ve 6',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=1774&MevzuatTur=1&MevzuatTertip=5',
            label: '1774 sayılı Kimlik Bildirme Kanunu, madde 6',
          },
          {
            href: 'https://csgb.gov.tr/uigm/tr/calisma-izni/calisma-izni-degerlendirme-kriterleri/',
            label: 'Çalışma izni değerlendirme kriterleri',
          },
        ],
        note: 'Bu yazı genel bilgi verir, hukuki danışmanlık yerine geçmez. Belediyelerin uygulaması değişebilir.',
      }}
      questions={questions}
    />
  );
}

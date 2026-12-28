import Link from 'next/link';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideTable } from '@/components/guide/GuideTable';
import { guidePath, guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.openHair;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'belge',
    title: 'Kimler açabilir',
    body: (
      <>
        <p>
          Belge şartını işyeri sahibi ya da salonda çalışan en az bir kişi karşılamalıdır. Yani
          ustalık belgeniz yoksa belgeli bir usta çalıştırarak salon açabilirsiniz. Şunlardan biri
          yeterlidir:
        </p>
        <ul>
          <li>Kuaförlük veya berberlik ustalık belgesi</li>
          <li>Meslek lisesinin ilgili alanından diploma</li>
          <li>Üniversitenin ilgili ön lisans veya lisans bölümünden diploma</li>
        </ul>
        <p>
          Özel kurs belgeniz varsa tarihine bakın: 2022’den önce alınanlar kazanılmış hak
          sayılabilir, sonrakiler kuaförlükte tek başına yetmeyebilir. Elinizdeki belgeyi yeri
          tutmadan önce belediyeye gösterin.
        </p>
        <p>
          Salonda çalışan herkesin de ustalık veya kalfalık belgesi ya da çıraklık sözleşmesi
          olmalıdır.
        </p>
      </>
    ),
  },
  {
    id: 'sira',
    title: 'Hangi iş ne zaman yapılır',
    body: (
      <>
        <GuideTable
          label="İşler, süreler ve başvuru yerleri"
          head={['İş', 'Süre', 'Nereye']}
          rows={[
            ['Yer ve belge kontrolü', 'Kira sözleşmesinden önce', 'Belediye'],
            ['Vergi kaydı', 'İşe başladıktan sonra en geç 10 gün', 'Vergi dairesi'],
            [
              'İşyeri açma ve çalışma ruhsatı',
              'Açılıştan önce',
              'İlçe belediyesi; belediye sınırı dışında il özel idaresi',
            ],
            ['Esnaf sicili', 'Çalışmaya başladıktan sonra 30 gün', 'Esnaf sicil müdürlüğü'],
            ['Çalışan bildirimi', 'Çalışan işe başlamadan önce', 'SGK'],
          ]}
        />
        <p>
          Ruhsat formu vergi ve sicil numaranızı da sorar. Belediyenizin hangi sırayı beklediğini
          baştan öğrenirseniz ikinci kez gitmezsiniz. Şirket kuruyorsanız esnaf sicili yerine
          ticaret siciline kaydolursunuz.
        </p>
      </>
    ),
  },
  {
    id: 'yer',
    title: 'Yeri tutmadan önce',
    body: (
      <ul>
        <li>
          <strong>Tapuya bakın.</strong> Tapuda mesken görünen dairede işyeri açmak için kat
          maliklerinin oybirliğiyle kararı gerekebilir.
        </li>
        <li>
          <strong>Pasaj veya handaysa sorun.</strong> Caddeye doğrudan bağlantısı olmayan yerlerde
          itfaiye raporu istenir.
        </li>
        <li>
          <strong>Cilt bakımı veya epilasyon da yapacaksanız söyleyin.</strong> Bu işler güzellik
          salonu şartlarına girer; ayrıntısı{' '}
          <Link href={guidePath(guides.openBeauty)}>güzellik salonu açma yazısında</Link>.
        </li>
      </ul>
    ),
  },
  {
    id: 'sartlar',
    title: 'Salonda aranan şartlar',
    body: (
      <>
        <p>
          Yönetmelik salonları üç sınıfa ayırır. Asgari metrekare yazmaz; sıcak ve soğuk su, iş
          kıyafeti ve dışarıdan içerinin görünmesini engelleyen pencere üç sınıfta da aranır.
        </p>
        <GuideTable
          label="Salon sınıfları ve şartları"
          head={['Sınıf', 'Öne çıkan ek şartlar']}
          rows={[
            [
              'Birinci',
              'Bekleme salonu, vestiyer, klima veya kalorifer, lavabolu tuvalet, sterilizatör ve otoklav, randevu sistemi',
            ],
            [
              'İkinci',
              'Aspiratörlü havalandırma, çalışma masalarının duvarında 1,5 metreye kadar fayans veya mermer, müşteri başına yıkanmış havlu',
            ],
            [
              'Üçüncü',
              'Su geçirmez zemin ve ızgaralı sifon, su geçirmez veya yağlı boya duvar, askılık',
            ],
          ]}
        />
        <p>
          Tablo özettir. Tadilata başlamadan önce sınıfınızın tam listesini yönetmelikten okuyun.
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
          <li>Salonu şartlara uygun hâle getirin; başvuru hazır işyeri için yapılır.</li>
          <li>Belediyenin başvuru ve beyan formunu doldurun.</li>
          <li>Beyanınız uygunsa ruhsat aynı gün verilir. Ruhsatı salonda görünen yere asın.</li>
          <li>
            Belediye bir ay içinde kontrole gelebilir. Eksik bulursa düzeltmeniz için bir kez 15 gün
            verir.
          </li>
        </ol>
        <p>Ruhsatsız açılan işyeri kapatılır.</p>
      </>
    ),
  },
  {
    id: 'atlanan',
    title: 'En çok atlananlar',
    body: (
      <ul>
        <li>
          <strong>Tabela:</strong> Yarım metrekareyi aşan veya ışıklı tabela ilan ve reklam
          vergisine girer. Beyannameyi tabelayı asmadan önce verin.
        </li>
        <li>
          <strong>Müzik:</strong> Salonda müzik çalmak için hak sahiplerinden veya meslek
          birliklerinden izin gerekir.
        </li>
        <li>
          <strong>İş güvenliği:</strong> Kuaförlük tehlikeli sınıftadır. Bir kişi bile
          çalıştırıyorsanız iş güvenliği uzmanı ve işyeri hekimi hizmeti almanız, risk
          değerlendirmesi yaptırmanız gerekir.
        </li>
        <li>
          <strong>Fiyat listesi:</strong> Müşterinin görebileceği yerde durmalıdır.{' '}
          <Link href={guidePath(guides.prices)}>Hazır şablonu</Link> doldurup yazdırabilirsiniz.
        </li>
      </ul>
    ),
  },
  {
    id: 'ilkgun',
    title: 'İlk müşteriden önce',
    body: (
      <p>
        Hizmetlerinizi, sürelerini ve fiyatlarını yazın. Randevuyu ilk günden tek yerde tutun;
        başlangıç için <Link href={guidePath(guides.book)}>randevu defteri şablonu</Link> yeterli
        olabilir. Onay ve hatırlatma için{' '}
        <Link href={guidePath(guides.messages)}>hazır mesajları</Link> kendi adınıza göre
        değiştirin.
      </p>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Ustalık belgem yok, kuaför açabilir miyim?',
    answer:
      'Evet, ustalık belgesi veya ilgili alanda diploması olan birini çalıştırarak açabilirsiniz. O kişi ayrılırsa şartı yeniden karşılamanız gerekir.',
  },
  {
    question: 'Evde kuaförlük yapabilir miyim?',
    answer:
      'Müşteri kabul ettiğiniz yer için ruhsat gerekir. Ev tapuda meskense kat maliklerinin kararı da istenebilir. Başlamadan önce belediyeye sorun.',
  },
  {
    question: '29 yaşından küçüğüm, vergi kolaylığı var mı?',
    answer:
      'İlk kez gelir vergisi mükellefi oluyorsanız ve 29 yaşını doldurmadıysanız kazancınızın bir kısmı üç yıl boyunca gelir vergisinden istisna olabilir. Şartlardan biri işe başlamayı süresinde bildirmektir; ayrıntıyı mali müşavirinize sorun.',
  },
];

/** RehberKuaforAcmak.png. Dayanakları ve hukukçu teyidi: H-11. */
export default function OpenHairSalonPage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'İlk günden randevu sayfanız olsun',
        text: 'Hizmetlerinizi ve çalışma saatlerinizi girince OMVILA size bir randevu sayfası açar. Bağlantıyı profilinize, QR kodunu vitrininize koyarsınız; müşteri boş saati kendisi seçer.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      sources={{
        links: [
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=20059207&MevzuatTur=21&MevzuatTertip=5',
            label:
              'İşyeri Açma ve Çalışma Ruhsatlarına İlişkin Yönetmelik, madde 5, 6, 12, 13, ek madde 2 ve Ek-1/M',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=3308&MevzuatTur=1&MevzuatTertip=5',
            label: '3308 sayılı Mesleki Eğitim Kanunu, madde 30',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=213&MevzuatTur=1&MevzuatTertip=4',
            label: '213 sayılı Vergi Usul Kanunu, madde 168',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=5362&MevzuatTur=1&MevzuatTertip=5',
            label: '5362 sayılı Esnaf ve Sanatkârlar Meslek Kuruluşları Kanunu, madde 68',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=6331&MevzuatTur=1&MevzuatTertip=5',
            label: '6331 sayılı İş Sağlığı ve Güvenliği Kanunu, madde 6 ve 10',
          },
        ],
        note: 'Bu yazı genel bilgi verir, hukuki danışmanlık yerine geçmez. Belediyelerin uygulaması değişebilir.',
      }}
      questions={questions}
    />
  );
}

import Link from 'next/link';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideTable } from '@/components/guide/GuideTable';
import { guidePath, guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.openBeauty;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'mudur',
    title: 'Sorumlu müdür ve çalışanlar',
    body: (
      <>
        <p>
          Salon açıkken bir güzellik uzmanı sorumlu müdür olarak orada bulunur. Yalnız bir salonda
          bu görevi üstlenebilir; aynı salonda müşteri de alabilir. Şu belgelerden biri aranır:
        </p>
        <ul>
          <li>İlgili alanda ustalık belgesi</li>
          <li>İlgili ön lisans, lisans veya meslek lisesi diploması</li>
          <li>En az 4. seviye kurs bitirme veya mesleki yeterlilik belgesi</li>
        </ul>
        <p>
          Öteki çalışanların kalfalık belgesi, ilgili diploması veya kurs bitirme belgesi olmalıdır.
          Kurs belgesiyle açacaksanız önce belediyeye sorun; işyeri açma belgesi için kurallar daha
          dardır.
        </p>
      </>
    ),
  },
  {
    id: 'olcu',
    title: 'Salonda aranan şartlar',
    body: (
      <>
        <GuideTable
          label="Salonda aranan şartlar"
          head={['Bölüm', 'Şart']}
          rows={[
            [
              'Hizmet birimi',
              'Cilt, epilasyon, vücut, el ve ayak, bronzlaştırma veya makyaj birimlerinden en az biri',
            ],
            ['Yatak konulan oda', 'En az 6 m²'],
            ['Bekleme salonu', 'En az 15 m², içinde karşılama bölümü'],
            ['Hijyen', 'Ayrı atık toplama ve sterilizasyon birimleri'],
            [
              'Su ve tuvalet',
              'Sürekli sıcak su, ihtiyaca yetecek duş, kadın ve erkek için ayrı tuvalet',
            ],
            [
              'Duvara asılacaklar',
              'Çalışanların belgeleri, ruhsat belgeleri, esnaf odasından onaylı ücret tarifesi',
            ],
          ]}
        />
        <p>
          Kuaför bölümü eklemek isteğe bağlıdır. Tadilattan önce yönetmeliğin tam listesini ve
          belediyenizin istediklerini karşılaştırın.
        </p>
      </>
    ),
  },
  {
    id: 'islemler',
    title: 'Yapılabilen ve yapılamayan işlemler',
    body: (
      <>
        <GuideTable
          label="Yapılabilen ve yapılamayan işlemler"
          head={['İşlem', 'Güzellik salonunda']}
          rows={[
            ['Kozmetik ürün ve cihazla cilt bakımı', 'Yapılır'],
            ['Ağda, manikür, pedikür, protez tırnak, kirpik', 'Yapılır'],
            ['Kalıcı makyaj', 'Yapılır'],
            ['IPL veya diode lazerle epilasyon', 'Cihaz ve belge şartıyla yapılır'],
            ['Lazer veya IPL ile leke, akne, damar işlemi', 'Yapılamaz, reklamı da yapılamaz'],
            ['Botoks, dolgu, mezoterapi ve iğneyle yapılan öteki işlemler', 'Yapılamaz'],
            ['Mekanik peeling, %30’un üstünde asitli peeling', 'Yapılamaz'],
            [
              'Bağımsız masaj hizmeti',
              'Yapılamaz; cilt ve vücut bakımının parçası olan masaj yapılır',
            ],
          ]}
        />
        <p>
          Salonda hekim çalıştırmanız sonucu değiştirmez. Bu işlemler sağlık kuruluşlarında yapılır.
        </p>
      </>
    ),
  },
  {
    id: 'epilasyon',
    title: 'Epilasyon cihazı kuralları',
    body: (
      <>
        <ul>
          <li>IPL cihazı 600-1200 nanometre aralığında olmalıdır.</li>
          <li>
            Diode lazer yalnız epilasyon için üretilmiş, seri atışlı ve en çok 20 J/cm² olmalıdır.
          </li>
          <li>Cihazı kullanan güzellik uzmanının belgesi olmalıdır.</li>
          <li>
            Yeni cihazı 20 iş günü içinde, sonra her yıl aralık sonunda belediyeye ve il sağlık
            müdürlüğüne bildirin. Ölçüm raporu da her yıl yenilenir.
          </li>
        </ul>
        <p>Cihazı satın almadan önce satıcıdan bu değerleri ve belgeleri yazılı isteyin.</p>
      </>
    ),
  },
  {
    id: 'reklam',
    title: 'Tabela ve reklam',
    body: (
      <ul>
        <li>
          Tabelada, ilanda ve basılı belgede “güzellik salonu” yazın. “Güzellik merkezi” çağrışımı
          yapan ifadeler yasaktır.
        </li>
        <li>Cihazın veya ürünün kanıtlanmamış etkisini vaat etmeyin.</li>
        <li>
          Yapamadığınız işlemin adını paylaşımlarınızda da kullanmayın. Reklam Kurulu 2026’da birçok
          salonun botoks, dolgu ve mezoterapi paylaşımını durdurdu.
        </li>
      </ul>
    ),
  },
  {
    id: 'adimlar',
    title: 'Açılış adımları',
    body: (
      <>
        <p>
          Vergi kaydı, belediye ruhsatı, esnaf sicili ve çalışan bildirimi kuaför salonuyla aynıdır.
          Süreleri <Link href={guidePath(guides.openHair)}>kuaför salonu açma yazısında</Link>{' '}
          bulursunuz. Güzellik salonları da tehlikeli sınıftadır; çalışanınız varsa iş güvenliği
          uzmanı ve işyeri hekimi hizmeti gerekir.
        </p>
        <p>
          Kalıcı makyaj gibi iğne kullanılan işlemlerde iğneyi delinmeyen kapta ayrı toplayın. Tıbbi
          atığın nasıl teslim edileceğini belediyeden öğrenin.
        </p>
      </>
    ),
  },
  {
    id: 'bilgi',
    title: 'Müşteri bilgisi alırken',
    body: (
      <p>
        Ad, telefon ve seans tarihi çoğu işlem için yeterlidir. Hastalık, hamilelik, ilaç gibi
        sağlık bilgileri kanunda özel korunan veridir; randevu listesine, deftere veya mesajlara
        yazmayın.
      </p>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Güzellik salonunda hekim çalışırsa botoks yapılabilir mi?',
    answer: 'Hayır. Yönetmelik, hekim çalışsa bile bu işlemleri güzellik salonunda yasaklar.',
  },
  {
    question: 'Güzellik uzmanlığı belgem yok, salon açabilir miyim?',
    answer:
      'Belgeli bir sorumlu müdür çalıştırarak açabilirsiniz. Müdür salon açık olduğu sürece orada bulunmalıdır.',
  },
  {
    question: 'Yalnız cilt bakımı ve makyaj için ruhsat alabilir miyim?',
    answer:
      'Evet. Yönetmelik hizmet birimlerinden en az birini ister, hepsini açmanız gerekmez. Sorumlu müdür, bekleme salonu ve öteki ortak şartlar yine aranır.',
  },
];

/** RehberGuzellikAcmak.png. Dayanakları ve hukukçu teyidi: H-11. */
export default function OpenBeautySalonPage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'Randevuyu ve paketi tek yerde izleyin',
        text: 'Her hizmet kendi süresiyle takvime oturur, dolu saate ikinci randevu yazılmaz. Sattığınız paketin kalan seansı müşteri kartında durur, hatırlatma kendiliğinden gider.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      sources={{
        links: [
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=20059207&MevzuatTur=21&MevzuatTertip=5',
            label: 'İşyeri Açma ve Çalışma Ruhsatlarına İlişkin Yönetmelik, ek madde 2 ve Ek-1/J',
          },
          {
            href: 'https://ticaret.gov.tr/data/5d1c9edd13b87615344cd4c8/_373_Reklam_Kurulu_Basin_Bulteni.pdf',
            label: 'Reklam Kurulu, 373. toplantı basın bülteni (10.09.2026)',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=6331&MevzuatTur=1&MevzuatTertip=5',
            label: '6331 sayılı İş Sağlığı ve Güvenliği Kanunu, madde 6',
          },
        ],
        note: 'Bu yazı genel bilgi verir, hukuki danışmanlık yerine geçmez. Belediyelerin uygulaması değişebilir.',
      }}
      questions={questions}
    />
  );
}

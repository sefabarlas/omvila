import Link from 'next/link';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import styles from '@/components/guide/guide.module.css';
import { GuideTable } from '@/components/guide/GuideTable';
import { MessageExample } from '@/components/guide/MessageExample';
import { Screenshot } from '@/components/Screenshot';
import { guidePath, guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';
import { reminderText } from '@/lib/site';

const guide = guides.noShow;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'olcun',
    title: 'Önce oranınızı ölçün',
    body: (
      <>
        <p>
          Gelmeme oranı, gelmeyen randevuların gelen ve gelmeyen randevuların toplamına
          bölünmesidir. Önceden haber verip iptal edenleri bu hesaba katmayın.
        </p>
        <GuideTable
          label="Örnek gelmeme oranı"
          head={['Ay', 'Gelen', 'Gelmeyen', 'Oran', 'Boş kalan saat']}
          rows={[
            ['Ekim', '184', '16', '%8', '12 saat'],
            ['Kasım', '190', '10', '%5', '7,5 saat'],
          ]}
        />
        <p>
          Rakamlar örnektir. Kendi oranınızı çıkarırken müşteriye ve hizmete göre de bakın;
          gelmeyenler belli kişilerde veya saatlerde toplanıyorsa önlemi oradan başlatın.
        </p>
      </>
    ),
  },
  {
    id: 'hatirlatma',
    title: '1. Hatırlatma gönderin',
    body: (
      <>
        <p>
          Bir gün önceki mesaj, gelemeyecek müşteriye haber verme fırsatı tanır. Aynı gün gönderilen
          kısa mesaj unutmayı önler. Hazır metinler{' '}
          <Link href={guidePath(guides.messages)}>randevu mesajı örneklerinde</Link>.
        </p>
        <p>
          Bunun etkisi sağlık randevularında ölçüldü. Yedi çalışmayı birleştiren 2013 tarihli bir
          Cochrane incelemesinde, hatırlatma almayanların %67,8’i, SMS alanların %78,6’sı
          randevusuna geldi. Salonlarda oran farklı olabilir; kendi rakamınızla karşılaştırın.
        </p>
      </>
    ),
  },
  {
    id: 'iptal',
    title: '2. İptali zorlaştırmayın',
    body: (
      <>
        <p>
          Gelemeyeceğini söylemek zahmetliyse müşteri susar. Mesajınıza nasıl haber vereceğini yazın
          ve iptal edeni sorgulamayın. Erken gelen iptal kayıp değildir, o saati başkasına
          verirsiniz.
        </p>
        <MessageExample
          title="Haber isteyen hatırlatma"
          text="Kuaför Defne: Yarın 14:30 randevunuz var. Gelemeyecekseniz bize yazmanız yeterli, saati başkasına verelim."
        />
      </>
    ),
  },
  {
    id: 'kapora',
    title: '3. Kaporayı seçerek isteyin',
    body: (
      <p>
        Herkesten kapora istemek düzenli müşteriyi yorar. Daha önce gelmeyenlerden ve balyaj, gelin
        saçı gibi uzun işlemlerden isteyin. Kuralı baştan yazmanız gerekir; örnek metin{' '}
        <Link href={guidePath(guides.deposit)}>kuaförde kapora yazısında</Link>.
      </p>
    ),
  },
  {
    id: 'bekleme',
    title: '4. Boşalan saati doldurun',
    body: (
      <>
        <p>
          Yer bulamayan müşterinin adını, istediği günü ve hizmeti not edin. Saat boşalınca sırayla
          yazın ve yanıt için süre verin; süre dolunca sıradakine geçin.
        </p>
        <MessageExample
          title="Boşalan saat teklifi"
          text="Kuaför Defne: Yarın 14:30 boşaldı. İsterseniz bugün 17:00’ye kadar yazın, sizin için ayıralım."
        />
      </>
    ),
  },
  {
    id: 'gelmeyince',
    title: 'Müşteri gelmediğinde ne yapmalı',
    body: (
      <>
        <ol>
          <li>15 dakika bekleyin, sonra arayın. Yolda olabilir.</li>
          <li>Ulaşamazsanız randevuyu “Gelmedi” olarak işaretleyin, silmeyin.</li>
          <li>Aynı gün kısa bir mesaj gönderin. Suçlamayın, yeni bir saat önerin.</li>
          <li>İkinci kez gelmezse sonraki randevuda kapora isteyin.</li>
        </ol>
        <MessageExample
          title="Gelmeyen müşteriye"
          text="Kuaför Defne: Bugün 14:30 randevunuzda sizi göremedik, umarız iyisinizdir. Yeni bir saat için bize yazabilirsiniz."
        />
        <MessageExample
          title="İkinci kez gelmeyene"
          text="Kuaför Defne: Yeni randevunuz için 300 TL kapora rica ediyoruz. Kapora toplam ücretten düşülür."
        />
      </>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Gelmeyen müşteriyi listeden silmeli miyim?',
    answer:
      'Silmeyin. Kaydı silerseniz kaç kez gelmediğini de kaybedersiniz. Sonraki randevuda kapora isteyebilirsiniz.',
  },
  {
    question: 'Gelmeyen müşteriden ücret isteyebilir miyim?',
    answer:
      'Baştan yazılı bir kural koymadıysanız istemeyin. Kapora aldıysanız önceden bildirdiğiniz kurala göre davranın.',
  },
  {
    question: 'Hatırlatmayı ne zaman göndermeliyim?',
    answer:
      'Bir gün önce ve randevudan iki saat önce. Uzun işlemlerde iki gün önce de haber verebilirsiniz.',
  },
];

/** RehberGelmeyen.png. */
export default function NoShowPage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'Bu dört önlem OMVILA’da birlikte çalışır',
        text: `Hatırlatma ${reminderText()} önce kendiliğinden gider. Kaporayı yalnız daha önce gelmeyen müşterilerden isteyebilirsiniz. Saat boşalınca bekleme listesindeki müşteriye teklif gider.`,
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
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
            href: 'https://www.cochrane.org/CD007458/COMMUN_mobile-phone-messaging-reminders-for-attendance-at-healthcare-appointments',
            label: 'Cochrane, randevu hatırlatma mesajları incelemesi (2013, CD007458)',
          },
        ],
      }}
      questions={questions}
    />
  );
}

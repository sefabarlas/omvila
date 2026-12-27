import Link from 'next/link';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideTable } from '@/components/guide/GuideTable';
import { MessageExample } from '@/components/guide/MessageExample';
import { guidePath, guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';
import { reminderText } from '@/lib/site';

const guide = guides.messages;

export const metadata = guideMetadata(guide);

// Mesajlar tek SMS'e sığar: en çok 150 karakter (docs/standartlar/bildirimler.md; testte denetlenir).
const content: GuideSection[] = [
  {
    id: 'onay',
    title: 'Randevu onay mesajı',
    body: (
      <>
        <p>
          Randevu alınır alınmaz gönderin. Müşteri saati yanlış anladıysa o an düzeltir.
          Örneklerdeki işletme adını, tarihi ve hizmeti kendinize göre değiştirin.
        </p>
        <MessageExample
          title="Kısa onay"
          text="Kuaför Defne: Sal 12 Oca 14:30 saç kesimi randevunuz onaylandı. Görüşmek üzere."
        />
        <MessageExample
          title="Değişiklik notuyla"
          text="Kuaför Defne: Sal 12 Oca 14:30 dip boya randevunuz onaylandı. Değişiklik için bu numarayı arayabilirsiniz."
        />
        <MessageExample
          title="İlk kez gelen müşteriye"
          text="Kuaför Defne: Sal 12 Oca 14:30 randevunuz onaylandı. Girişimiz caddeden, 2. kat. Yol tarifi için bizi arayabilirsiniz."
        />
      </>
    ),
  },
  {
    id: 'hatirlatma',
    title: 'Randevu hatırlatma mesajı',
    body: (
      <>
        <p>
          Bir gün önceki mesaj, gelemeyecek müşteriye haber verme fırsatı tanır; saat boş kalmadan
          başkasına verirsiniz. Aynı gün gönderilen kısa mesaj ise unutmayı önler.
        </p>
        <MessageExample
          title="Bir gün önce"
          text="Hatırlatma: Yarın 14:30’da Kuaför Defne’de randevunuz var. Gelemeyecekseniz bugün haber verin, saati başkasına verelim."
        />
        <MessageExample title="Aynı gün" text="Bugün 14:30’da Kuaför Defne’de görüşmek üzere." />
        <MessageExample
          title="Uzun işlem için"
          text="Hatırlatma: Yarın 10:00’da balyaj randevunuz var, yaklaşık 3 saat sürer. Değişiklik için bugün bizi arayın. Kuaför Defne"
        />
      </>
    ),
  },
  {
    id: 'iptal',
    title: 'Randevu iptal ve değişiklik mesajı',
    body: (
      <>
        <p>İptali siz yapıyorsanız yeni bir saat önerin. Nedeni uzun uzun açıklamak gerekmez.</p>
        <MessageExample
          title="Salon iptal ettiğinde"
          text="Kuaför Defne: Sal 12 Oca 14:30 randevunuzu iptal etmek zorunda kaldık. Çarşamba 11:00 veya 16:00 uygun mu?"
        />
        <MessageExample
          title="Saat değiştiğinde"
          text="Kuaför Defne: Randevunuz Çar 13 Oca 11:00 olarak güncellendi. Uymuyorsa bugün haber verin."
        />
        <MessageExample
          title="Müşteri iptal ettiğinde"
          text="Kuaför Defne: Sal 12 Oca 14:30 randevunuz iptal edildi. Yeni bir saat için bize yazabilirsiniz."
        />
      </>
    ),
  },
  {
    id: 'kapora',
    title: 'Kapora mesajı',
    body: (
      <>
        <p>
          Tutarı ve son saati net yazın. IBAN’ı ve alıcı adını ayrı bir mesajda gönderirseniz
          müşteri kopyalarken hata yapmaz. Kuralı nasıl kuracağınızı{' '}
          <Link href={guidePath(guides.deposit)}>kuaförde kapora yazısında</Link> anlattık.
        </p>
        <MessageExample
          title="Kapora beklerken"
          text="Kuaför Defne: Sal 12 Oca 14:30 için 300 TL kaporayı bugün 18:00’e kadar gönderin. Hesap bilgileri bir sonraki mesajda."
        />
        <MessageExample
          title="Kapora gelince"
          text="Kuaför Defne: 300 TL kaporanız alındı, Sal 12 Oca 14:30 randevunuz kesinleşti."
        />
      </>
    ),
  },
  {
    id: 'zaman',
    title: 'Hangi mesaj ne zaman gönderilir',
    body: (
      <>
        <GuideTable
          label="Mesajların gönderilme zamanı"
          head={['Mesaj', 'Ne zaman', 'Neden']}
          rows={[
            ['Onay', 'Randevu alınınca', 'Yanlış anlaşılan saat hemen düzelir'],
            ['Hatırlatma', 'Bir gün önce', 'Gelemeyecek olan haber verir, saat boş kalmaz'],
            ['Kısa hatırlatma', 'Aynı gün, 2 saat önce', 'Unutmayı önler'],
            ['İptal veya değişiklik', 'Karar verilir verilmez', 'Müşteri yola çıkmadan öğrenir'],
          ]}
        />
        <p>
          Gece 22:00 ile sabah 08:00 arasında mesaj göndermeyin; hatırlatma o saate denk geliyorsa
          sabaha bırakın.
        </p>
      </>
    ),
  },
  {
    id: 'izin',
    title: 'Hatırlatma için müşteri izni gerekir mi',
    body: (
      <>
        <p>
          Randevu bilgisi veren mesaj reklam değildir. Yönetmelik, devam eden bir işleme ilişkin
          bildirimlerde önceden onay aramaz; şartı, mesajda bir ürün veya hizmetin tanıtılmamasıdır.
        </p>
        <p>
          Hatırlatmanın sonuna indirim veya kampanya eklerseniz mesaj ticari iletiye döner ve
          müşterinin önceden onayı gerekir. İkisini ayrı tutun.
        </p>
      </>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Mesajda müşterinin adını yazmalı mıyım?',
    answer:
      'Zorunlu değil. Adı yazacaksanız ad yeterlidir; soyadı ve yapılan işlemin ayrıntısını yazmayın, mesajı başkası da görebilir.',
  },
  {
    question: 'Bir SMS kaç karakterdir?',
    answer:
      'Türkçe karakterli mesajda sınır daha düşüktür ve operatör sona kendi kodunu ekler. 150 karakteri geçmezseniz mesaj tek SMS olarak gider.',
  },
];

/** RehberMesaj.png. Müşteri izni bölümünün dayanağı: H-09. */
export default function MessageExamplesPage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'OMVILA bu mesajları sizin yerinize gönderir',
        text: `Randevu alınınca onay, ${reminderText()} önce hatırlatma, saat değişince ya da iptal olunca bilgi mesajı kendiliğinden gider. Müşteri mesajdaki bağlantıdan randevusunu değiştirir.`,
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      sources={{
        links: [
          {
            href: 'https://resmigazete.gov.tr/eskiler/2015/07/20150715-4.htm',
            label: 'Ticari İletişim ve Ticari Elektronik İletiler Hakkında Yönetmelik, madde 6',
          },
        ],
      }}
      questions={questions}
    />
  );
}

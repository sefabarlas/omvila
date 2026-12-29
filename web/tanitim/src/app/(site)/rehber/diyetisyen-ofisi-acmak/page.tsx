import Link from 'next/link';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import { GuideTable } from '@/components/guide/GuideTable';
import { guidePath, guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.openDietitian;

export const metadata = guideMetadata(guide);

const content: GuideSection[] = [
  {
    id: 'kim',
    title: 'Kim açabilir',
    body: (
      <>
        <ul>
          <li>
            Beslenme ve diyetetik lisans mezunu, mesleğini serbest yapma yetkisi olan Türk vatandaşı
            diyetisyen açar.
          </li>
          <li>Şirket adına ruhsat verilmez.</li>
          <li>
            Aynı unvandan en fazla üç kişi ortak ofis açabilir. Her biri ayrı ruhsat alır ve ayrı
            odada çalışır.
          </li>
          <li>
            Bir diyetisyenin tek ofisi olur, şube açılmaz. Ofisi olan diyetisyen başka bir sağlık
            kuruluşunda çalışamaz.
          </li>
        </ul>
        <p>
          Bu kurallar 29 Mart 2025’te yayımlanan yönetmelikle geldi. Daha önce açılmış ofislere
          ruhsat için 31 Aralık 2025’e kadar süre verilmişti.
        </p>
      </>
    ),
  },
  {
    id: 'ofis',
    title: 'Ofiste aranan şartlar',
    body: (
      <>
        <GuideTable
          label="Ofiste aranan şartlar"
          head={['Bölüm', 'Şart']}
          rows={[
            ['Uygulama odası', 'En az 10 m², içinde lavabo; kişi başına en fazla iki oda'],
            ['Bekleme salonu', 'En az 8 m²; her ek uygulama odası için 5 m² daha'],
            ['Tuvalet', 'Engelli kullanımına uygun; kapısı dışa açılır veya sürgülü'],
            ['Bina', 'Müstakil bina veya binanın bağımsız bir bölümü'],
            [
              'Duvara asılacaklar',
              'Ruhsat, diploma ve çalışma belgeleri; bekleme salonunda Sağlık Bakanlığı İletişim Merkezi karekodu',
            ],
          ]}
        />
        <p>
          Ölçülerde yüzde 10’a kadar sapma kabul edilir. Apartman dairesi tutacaksanız tapudaki
          niteliğe ve yönetim planına bakın, il sağlık müdürlüğüne önceden sorun.
        </p>
        <p>
          <strong>Zorunlu donanım:</strong> baskül, boy ölçer, mezura, deri kıvrım kalınlığı ölçer,
          besin replikaları veya kataloğu, değerlendirme ve izlem formları.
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
          <li>
            Belgeleri hazırlayın: başvuru dilekçesi, cihaz listesi, tapu veya kira sözleşmesi,
            ölçekli kroki, yangın önlemi belgesi, yapı kullanma izni ve diplomanız.
          </li>
          <li>
            İl sağlık müdürlüğüne başvurun. Eksik varsa 10 iş günü içinde bildirilir, tamamlamak
            için 30 iş gününüz olur.
          </li>
          <li>Belgeler tamsa ofis, başvurudan sonra en geç 30 iş günü içinde yerinde incelenir.</li>
          <li>
            Eksik bulunmazsa ruhsat düzenlenir. Altı ay içinde çalışmaya başlamazsanız iptal edilir.
          </li>
        </ol>
        <p>
          Ruhsat devredilmez; taşınırsanız yeniden başvurursunuz. Belge bedeli her yıl değişir,
          başvuru gününde müdürlükten öğrenin.
        </p>
        <p>
          Belediye ruhsatının ayrıca gerekip gerekmediği mevzuatta açık yazmıyor. İlçe belediyesine
          yazılı sorun ve cevabı saklayın.
        </p>
      </>
    ),
  },
  {
    id: 'yetki',
    title: 'Danışan ve hasta ayrımı',
    body: (
      <>
        <p>
          Sağlıklı kişiye beslenme programını kendiniz hazırlarsınız. Hastalığı olan kişiyle,
          hekimin tanısı ve yönlendirmesi üzerine çalışırsınız.
        </p>
        <ul>
          <li>Teşhis koyamaz, tahlil isteyemezsiniz.</li>
          <li>Ofiste gıda takviyesi satamaz, bulunduramazsınız.</li>
          <li>Hasta için her uygulamada yazılı rıza alırsınız.</li>
        </ul>
      </>
    ),
  },
  {
    id: 'tanitim',
    title: 'Tabela ve tanıtım kuralları',
    body: (
      <>
        <GuideTable
          label="Tabela ve tanıtım kuralları"
          head={['Konu', 'Kural']}
          rows={[
            ['Tabelada ad', 'Adınız ve unvanınız yazar; “uzman” yazılmaz'],
            [
              'Dış tabela',
              'En fazla 4 m², en fazla iki renk; “Özel Sağlık Meslek Hizmet Birimi” ibaresi bulunur',
            ],
            ['Ücret ve indirim', 'Tanıtımda ücret, indirim ve kampanya bilgisi verilemez'],
            ['Danışan yorumu', 'Teşekkür ve övgü sözleri reklam amacıyla paylaşılamaz'],
            ['Çekiliş ve hediye', 'Yapılamaz'],
            ['Ücretli reklam', 'Sponsorlu tanıtım, açılıştan sonraki ilk bir ayla sınırlıdır'],
          ]}
        />
        <p>
          Bu kurallar internet siteniz ve sosyal medya hesabınız için de geçerlidir. Çalışma
          saatlerinizi, adresinizi ve sağlığı koruyucu bilgileri paylaşabilirsiniz.
        </p>
      </>
    ),
  },
  {
    id: 'kayit',
    title: 'Kayıt, online görüşme ve vergi',
    body: (
      <>
        <ul>
          <li>
            <strong>Danışan kaydı:</strong> Verileri, Sağlık Bakanlığında tescilli bir sağlık bilgi
            yönetim sisteminde tutmanız gerekir. Randevu programı bunun yerine geçmez.
          </li>
          <li>
            <strong>Online görüşme:</strong> Uzaktan sağlık hizmeti ayrı izin ister. Başlamadan önce
            il sağlık müdürlüğüne sorun.
          </li>
          <li>
            <strong>Vergi:</strong> Kazancınız serbest meslek kazancıdır, her tahsilatta makbuz
            kesersiniz. KDV oranı hekim yönlendirmesi olup olmamasına göre değişebilir; mali
            müşavirinize danışın.
          </li>
        </ul>
        <p>
          Ruhsatsız çalışmanın sonucu ağırdır: hizmet durdurulur, para cezası kesilir ve suç
          duyurusunda bulunulur. Hizmete danışmanlık veya koçluk demek bunu değiştirmez.
        </p>
      </>
    ),
  },
  {
    id: 'ilkgun',
    title: 'İlk danışandan önce',
    body: (
      <p>
        İlk görüşme ile kontrol görüşmesinin süresini ayrı belirleyin. Randevu notuna kilo, hastalık
        veya tahlil bilgisi yazmayın; bunlar sağlık kaydında kalmalı. Hatırlatma mesajında tarih,
        saat ve adres yeter; örnekleri{' '}
        <Link href={guidePath(guides.messages)}>randevu hatırlatma mesajları</Link> yazısında.
      </p>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Diyetisyen evde danışan kabul edebilir mi?',
    answer:
      'Danışan kabul etmek için ruhsatlı bir birim gerekir ve oda, bekleme salonu, tuvalet şartları aranır. Oturduğunuz ev için il sağlık müdürlüğüne sormadan başlamayın.',
  },
  {
    question: 'Ofis açmadan online diyetisyenlik yapabilir miyim?',
    answer:
      'Hayır. Kendi adınıza ruhsatlı bir birim olmadan danışmanlık veya koçluk adıyla da hizmet verilemez. Uzaktan hizmetin ayrıca izni vardır.',
  },
  {
    question: 'Instagram’da danışanımın önce ve sonra fotoğrafını paylaşabilir miyim?',
    answer:
      'Görsel paylaşımı yazılı onay ve ayrıntılı şartlara bağlıdır. Hangi görselin bu kapsama girdiğini il sağlık müdürlüğüne sormadan paylaşmayın.',
  },
];

/** RehberDiyetisyen.png. Dayanakları ve hukukçu teyidi: H-14. */
export default function OpenDietitianOfficePage() {
  return (
    <GuideArticle
      guide={guide}
      content={content}
      product={{
        title: 'Randevuyu ayrı, sağlık kaydını ayrı tutun',
        text: 'OMVILA randevu takviminizi ve hatırlatmalarınızı tutar; sağlık bilgisi istemez. İlk görüşme ve kontrol için ayrı süre girersiniz, danışan boş saati bağlantınızdan seçer.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
      }}
      sources={{
        links: [
          {
            href: 'https://www.resmigazete.gov.tr/eskiler/2025/03/20250329-1.htm',
            label:
              'Sağlık Meslek Mensuplarının Serbest Meslek İcrası Hakkında Yönetmelik (Resmî Gazete, 29.03.2025; değişiklik 15.08.2025)',
          },
          {
            href: 'https://www.resmigazete.gov.tr/eskiler/2025/11/20251112-2.htm',
            label:
              'Sağlık Hizmetlerinde Tanıtım ve Bilgilendirme Faaliyetleri Hakkında Yönetmelik (Resmî Gazete, 12.11.2025)',
          },
          {
            href: 'https://www.resmigazete.gov.tr/eskiler/2022/02/20220210-2.htm',
            label:
              'Uzaktan Sağlık Hizmetlerinin Sunumu Hakkında Yönetmelik (Resmî Gazete, 10.02.2022)',
          },
          {
            href: 'https://www.mevzuat.gov.tr/mevzuat?MevzuatNo=1219&MevzuatTur=1&MevzuatTertip=3',
            label: '1219 sayılı Kanun, ek madde 13',
          },
        ],
        note: 'Bu yazı genel bilgi verir, hukuki danışmanlık yerine geçmez. Yönetmeliğe karşı açılmış davalar var, başvurudan önce güncel metne bakın.',
      }}
      questions={questions}
    />
  );
}

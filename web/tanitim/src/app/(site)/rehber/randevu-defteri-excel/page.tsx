import { Download } from 'lucide-react';
import type { FaqItem } from '@/components/Faq';
import { GuideArticle } from '@/components/guide/GuideArticle';
import type { GuideSection } from '@/components/guide/GuideArticle';
import styles from '@/components/guide/guide.module.css';
import { GuideTable } from '@/components/guide/GuideTable';
import { Screenshot } from '@/components/Screenshot';
import ui from '@/components/ui.module.css';
import { cx } from '@/lib/cx';
import { guides } from '@/lib/guides';
import { guideMetadata } from '@/lib/metadata';

const guide = guides.book;

export const metadata = guideMetadata(guide);

/** scripts/randevu-defteri.py üretir; anlatılan sayfa, sütun ve uyarılar dosyadakiyle aynıdır. */
const templateFile = '/rehber/omvila-randevu-defteri.xlsx';

const content: GuideSection[] = [
  {
    id: 'sutunlar',
    title: 'Defterde hangi sütunlar olmalı',
    body: (
      <>
        <GuideTable
          label="Örnek randevu defteri"
          head={['Saat', 'Müşteri', 'Hizmet', 'Süre', 'Personel', 'Durum']}
          rows={[
            ['09:30', 'Deniz A.', 'Saç kesimi', '45 dk', 'Selin', 'Geldi'],
            ['10:15', 'Ece K.', 'Dip boya', '90 dk', 'Selin', 'Onaylandı'],
            ['10:30', 'Mert T.', 'Sakal tıraşı', '20 dk', 'Kaan', 'Onaylandı'],
            ['12:00', 'Nil S.', 'Fön', '30 dk', 'Selin', 'İptal'],
          ]}
        />
        <p>
          Şablonda bunlara tarih, telefon, ücret ve kapora sütunları eklidir. İptal olan veya
          gelinmeyen randevunun satırını silmeyin, durumunu yazın. Kimin ne sıklıkla gelmediğini
          ancak böyle görürsünüz.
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
          Dosyayı açın, <strong>Hizmetler</strong> sayfasına kendi hizmetlerinizi ve sürelerini
          yazın.
        </li>
        <li>
          <strong>Randevular</strong> sayfasında her randevu için bir satır doldurun; hizmeti ve
          durumu listeden seçin, bitiş saati kendiliğinden hesaplanır.
        </li>
        <li>
          Güne bakmak için tarih sütununu süzün. Aynı personelin saatleri üst üste binerse satır
          renklenir.
        </li>
        <li>Haftada bir dosyanın kopyasını alın.</li>
      </ol>
    ),
  },
  {
    id: 'karsilastirma',
    title: 'Kâğıt, Excel ve randevu programı',
    body: (
      <GuideTable
        label="Kâğıt defter, Excel ve randevu programı karşılaştırması"
        head={['', 'Kâğıt defter', 'Excel', 'Randevu programı']}
        rows={[
          ['Başlamak', 'Hemen', 'Şablonla birkaç dakika', 'Hizmet ve personel girilir'],
          ['Aynı anda birden çok kişi', 'Olmaz', 'Paylaşılan dosyada', 'Her telefondan'],
          ['Çakışma uyarısı', 'Yok', 'Şablonda renkle', 'Dolu saat seçilemez'],
          ['Hatırlatma mesajı', 'Elle', 'Elle', 'Kendiliğinden'],
          ['Müşterinin kendi randevu alması', 'Yok', 'Yok', 'Bağlantı veya QR ile'],
          ['Ücret', 'Defter parası', 'Excel’iniz varsa yok', 'Aylık ücret'],
        ]}
      />
    ),
  },
  {
    id: 'yetmez',
    title: 'Defter ne zaman yetmez',
    body: (
      <>
        <p>
          Tek başınıza ve günde birkaç randevuyla çalışıyorsanız defter ya da Excel yeterli
          olabilir. Şunlar sık oluyorsa programa geçme zamanıdır:
        </p>
        <ul>
          <li>İki müşteri aynı saate yazılıyor.</li>
          <li>Telefon, siz çalışırken çalıyor ve randevu kaçıyor.</li>
          <li>Müşteri unuttuğu için saat boş kalıyor.</li>
          <li>Defter salonda, siz evdeyken randevu soruluyor.</li>
        </ul>
      </>
    ),
  },
  {
    id: 'veri',
    title: 'Müşteri bilgisi yazarken',
    body: (
      <p>
        Ad ve telefon kişisel veridir. Randevu için gerekmeyen bilgiyi yazmayın; hastalık, alerji,
        hamilelik gibi sağlık bilgilerini deftere hiç yazmayın. Excel dosyasını parolayla koruyun,
        eski defterleri çöpe atmadan önce okunmaz hâle getirin.
      </p>
    ),
  },
];

const questions: FaqItem[] = [
  {
    question: 'Şablon ücretli mi?',
    answer: 'Hayır. İndirmek için üyelik veya e-posta istenmez.',
  },
  {
    question: 'Google E-Tablolar’da açılır mı?',
    answer: 'Evet. Dosyayı Google Drive’a yükleyip E-Tablolar ile açabilirsiniz.',
  },
  {
    question: 'Randevu defteri 2027 için mi?',
    answer: 'Şablon tarihe bağlı değildir; 2027 boyunca ve sonrasında kullanabilirsiniz.',
  },
];

/** RehberDefter.png. */
export default function AppointmentBookPage() {
  return (
    <GuideArticle
      guide={guide}
      intro={
        <div className={styles.download}>
          <div>
            <p className={styles.downloadTitle}>Randevu defteri şablonu 2027</p>
            <p className={styles.downloadNote}>Excel dosyası (.xlsx) · Üyelik gerekmez</p>
          </div>
          <a href={templateFile} download className={cx(ui.button, ui.large, ui.primary)}>
            <Download size={18} aria-hidden />
            Şablonu indir
          </a>
        </div>
      }
      content={content}
      product={{
        title: 'Defterinizdeki müşterileri OMVILA’ya taşıyın',
        text: 'Excel’deki müşteri listenizi CSV olarak kaydedip salon paneline aktarırsınız. Takvim dolu saate ikinci randevu yazdırmaz, hatırlatmalar kendiliğinden gider.',
        link: { href: '/#ozellikler', label: 'Özellikleri görün' },
        shot: (
          <Screenshot
            kind="panel"
            alt="Salon panelinde günlük takvim"
            className={styles.productShot}
          />
        ),
      }}
      questions={questions}
    />
  );
}

import { Banknote, CalendarCheck, MessageSquare } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';

/** Rehber yazısının liste, başlık ve arama bilgisi; gövdesi yazının kendi sayfasında (T-190). */
export interface Guide {
  slug: string;
  name: string;
  icon: LucideIcon;
  /** Rehber listesindeki kart metni. */
  summary: string;
  metaTitle: string;
  metaDescription: string;
  title: string;
  lead: string;
  /** Yazının başındaki "Kısa cevap". */
  answer: string;
  /** YYYY-AA-GG; metin değişince `updated` yükselir. */
  published: string;
  updated: string;
}

/** Sıra rehber listesindeki sıradır. */
export const guides = {
  messages: {
    slug: 'randevu-mesaji-ornekleri',
    name: 'Randevu mesajı örnekleri',
    icon: MessageSquare,
    summary:
      'Kopyalayıp kendi adınızla gönderebileceğiniz kısa mesajlar ve ne zaman gönderileceği.',
    metaTitle: 'Randevu mesajı örnekleri: onay, hatırlatma, iptal · OMVILA',
    metaDescription:
      'Kopyalayıp kullanabileceğiniz randevu onay, hatırlatma, iptal ve kapora mesajı örnekleri. Hangi mesajın ne zaman gönderileceği ve tek SMS’e sığdırma.',
    title: 'Randevu mesajı örnekleri: onay, hatırlatma, iptal',
    lead: 'Kuaför, berber, güzellik salonu, spa ve diyetisyenler için kopyalayıp kullanabileceğiniz mesajlar.',
    answer:
      'İyi bir randevu mesajında işletmenizin adı, tarih ve saat, hizmet ve değişiklik için ne yapılacağı yazar. Randevu alınınca onay, bir gün önce hatırlatma gönderin. Tek SMS’e sığması için 150 karakteri geçmeyin.',
    published: '2026-12-26',
    updated: '2026-12-26',
  },
  deposit: {
    slug: 'kuafor-kapora-iadesi',
    name: 'Kuaförde kapora',
    icon: Banknote,
    summary:
      'Kaporayı kimden, nasıl isteyeceğiniz ve hangi durumda iade edeceğiniz; hazır kural metniyle.',
    metaTitle: 'Kuaför kaporası iade edilir mi? Kapora kuralı örneği · OMVILA',
    metaDescription:
      'Kuaförde kapora hangi durumda iade edilir, kanun ne diyor, müşteriden nasıl istenir? Kopyalayabileceğiniz kapora kuralı ve mesaj örneğiyle.',
    title: 'Kuaförde kapora: nasıl istenir, iade edilir mi?',
    lead: 'Kapora boş kalan saati azaltır, belirsiz kalırsa tartışma çıkarır. Kuralı baştan yazmak ikisini de çözer.',
    answer:
      'Randevuyu salon iptal ederse kaporanın tamamı iade edilir. Müşteri vazgeçerse sonuç, baştan ne kararlaştırdığınıza bağlıdır. Kanuna göre kapora kendiliğinden “cayma parası” sayılmaz; iade etmeyeceğiniz durumları müşteri ödemeden önce yazılı bildirin.',
    published: '2026-12-26',
    updated: '2026-12-26',
  },
  book: {
    slug: 'randevu-defteri-excel',
    name: 'Randevu defteri ve Excel şablonu',
    icon: CalendarCheck,
    summary:
      'İndirip kullanabileceğiniz 2027 Excel şablonu ve defteri karıştırmadan tutmanın yolu.',
    metaTitle: 'Randevu defteri 2027: ücretsiz Excel şablonu · OMVILA',
    metaDescription:
      'Kuaför, berber ve güzellik salonları için ücretsiz randevu defteri Excel şablonu. Bitiş saatini hesaplar, çakışan randevuyu renklendirir; üyelik gerekmez.',
    title: 'Randevu defteri: Excel şablonu ve doğru kullanımı',
    lead: 'Kuaför, berber ve güzellik salonları için 2027 şablonu; defterde ne yazmalı, ne zaman yetmez.',
    answer:
      'Randevu defterinde her satır bir randevudur: tarih, saat, müşteri, telefon, hizmet, süre, personel ve durum. Süreyi yazmak en çok atlanan ama çakışmayı önleyen bilgidir. Hazır Excel şablonunu ücretsiz indirebilirsiniz.',
    published: '2026-12-26',
    updated: '2026-12-26',
  },
} satisfies Record<string, Guide>;

export const guideList: Guide[] = Object.values(guides);

export function guidePath(guide: Guide): string {
  return `/rehber/${guide.slug}/`;
}

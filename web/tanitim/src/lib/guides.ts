import {
  Banknote,
  CalendarCheck,
  CalendarX2,
  ClipboardList,
  Megaphone,
  MessageSquare,
  Scissors,
  Sparkles,
  Tag,
  Undo2,
} from 'lucide-react';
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
  sessions: {
    slug: 'musteri-takip-formu',
    name: 'Müşteri ve seans takip formu',
    icon: ClipboardList,
    summary:
      'Paketli müşterinin kaç seansı kaldığını gösteren Excel şablonu ve imzalı seans formu.',
    metaTitle: 'Müşteri ve seans takip formu: ücretsiz Excel şablonu · OMVILA',
    metaDescription:
      'Güzellik salonu, kuaför ve spa için ücretsiz müşteri ve seans takip formu. Kalan seansı ve ödemeyi hesaplayan Excel, imza yeri olan A4 çıktı.',
    title: 'Müşteri ve seans takip formu: Excel ve çıktı',
    lead: 'Güzellik salonu, kuaför ve spa için: kim hangi paketi aldı, kaç seans kullandı, ne kadar ödeme kaldı.',
    answer:
      'Seans takip formunda müşterinin adı, paketin adı, toplam seans, geçerlilik tarihi ve her seansın tarihi yazar. Kalan seansı elle silip yazmayın; yapılan seansları sayarak bulun. Hazır Excel şablonu bunu kendisi hesaplar.',
    published: '2026-12-27',
    updated: '2026-12-27',
  },
  prices: {
    slug: 'kuafor-fiyat-listesi',
    name: 'Kuaför ve berber fiyat listesi',
    icon: Tag,
    summary:
      'A4 yazdırılan Excel fiyat listesi, hazır hizmet başlıkları ve tartışma çıkarmayan yazım.',
    metaTitle: 'Kuaför ve berber fiyat listesi: ücretsiz şablon · OMVILA',
    metaDescription:
      'Kuaför, berber ve güzellik salonu için A4 yazdırılan ücretsiz Excel fiyat listesi şablonu. Hizmet adını net yazma ve fiyatı hesaplama örnekleriyle.',
    title: 'Kuaför fiyat listesi: şablon ve doğru yazım',
    lead: 'Kuaför, berber ve güzellik salonu için düzenlenebilir liste; hizmeti nasıl yazmalı, fiyatı neye göre belirlemeli.',
    answer:
      'İyi bir fiyat listesinde hizmetin adı, neyi kapsadığı, vergiler dâhil fiyatı ve fiyatın başladığı tarih yazar. Saç boyuna göre değişen işlemi tek satıra sıkıştırmayın, her boyu ayrı satır yapın. Hazır Excel şablonunu doldurup A4 yazdırabilirsiniz.',
    published: '2026-12-27',
    updated: '2026-12-28',
  },
  noShow: {
    slug: 'randevuya-gelmeyen-musteri',
    name: 'Randevuya gelmeyen müşteri',
    icon: CalendarX2,
    summary: 'Gelmeme oranınızı hesaplama, dört önlem ve gelmeyen müşteriye yazılacak mesajlar.',
    metaTitle: 'Randevuya gelmeyen müşteri nasıl azaltılır? · OMVILA',
    metaDescription:
      'Salonda randevuya gelmeyen müşteriyi azaltmanın dört yolu: hatırlatma, haber vermeyi basit tutma, seçerek kapora ve bekleme listesi. Hazır mesajlarla.',
    title: 'Randevuya gelmeyen müşteri nasıl azaltılır?',
    lead: 'Boş kalan saat geri gelmez. Önce ne kadar kaybettiğinizi ölçün, sonra önlemleri sırayla deneyin.',
    answer:
      'Bir gün önce hatırlatma gönderin, iptal etmeyi tek mesajlık iş hâline getirin, sık gelmeyenden ve uzun işlemden kapora isteyin, boşalan saati bekleyen müşteriye teklif edin. Hangisinin işe yaradığını görmek için gelmeme oranınızı her ay yazın.',
    published: '2026-12-27',
    updated: '2026-12-27',
  },
  openHair: {
    slug: 'kuafor-salonu-acmak',
    name: 'Kuaför ve berber salonu açmak',
    icon: Scissors,
    summary:
      'Ustalık belgesi, ruhsat, vergi ve sicil: hangi iş, hangi sırayla ve ne kadar sürede yapılır.',
    metaTitle: 'Kuaför salonu nasıl açılır? Belge, ruhsat, süreler · OMVILA',
    metaDescription:
      'Kuaför veya berber salonu açmak için ustalık belgesi, belediye ruhsatı, vergi kaydı ve esnaf sicili: hangi iş, hangi sırayla ve ne kadar sürede yapılır.',
    title: 'Kuaför ve berber salonu nasıl açılır?',
    lead: 'Belgeden ruhsata, vergi kaydından ilk müşteriye kadar yapılacaklar ve süreleri.',
    answer:
      'Sizin veya bir çalışanınızın ustalık belgesi ya da alanında diploması olmalı. Salonu ruhsat şartlarına göre hazırlayın ve açmadan önce belediyeden ruhsat alın. Vergi dairesine 10 gün, esnaf siciline 30 gün içinde kaydolmanız gerekir.',
    published: '2026-12-28',
    updated: '2026-12-28',
  },
  openBeauty: {
    slug: 'guzellik-salonu-acmak',
    name: 'Güzellik salonu açmak',
    icon: Sparkles,
    summary:
      'Sorumlu müdür, oda ölçüleri, epilasyon cihazı kuralları ve salonda yapılamayan işlemler.',
    metaTitle: 'Güzellik salonu açmak: şartlar, yasak işlemler · OMVILA',
    metaDescription:
      'Güzellik salonu açmak için sorumlu müdür belgesi, oda ölçüleri ve ruhsat şartları; epilasyon cihazı kuralları ve salonda yapılamayan işlemler.',
    title: 'Güzellik salonu açmak: şartlar ve yasak işlemler',
    lead: 'Ruhsat için aranan belge ve ölçüler, salonda yapılabilen ve yapılamayan işlemler.',
    answer:
      'Güzellik salonunda çalışma saatleri boyunca belgeli bir sorumlu müdür bulunmalı, bekleme salonu en az 15, yatak konulan oda en az 6 metrekare olmalıdır. Botoks, dolgu, mezoterapi gibi işlemler hekim çalışsa bile yapılamaz. Tabelada “güzellik merkezi” değil “güzellik salonu” yazılır.',
    published: '2026-12-28',
    updated: '2026-12-28',
  },
  refunds: {
    slug: 'paket-iptali-iade',
    name: 'Paket iptali ve iade',
    icon: Undo2,
    summary: 'Cayma süreleri, kalan seansın hesabı ve paketi satarken yazılacak iade kuralı.',
    metaTitle: 'Paket iptali: kalan seansın iadesi nasıl hesaplanır? · OMVILA',
    metaDescription:
      'Müşteri seans paketini yarıda bırakırsa iade nasıl hesaplanır, cayma süresi kaç gün? Örnek hesap ve kopyalayabileceğiniz iade kuralı metniyle.',
    title: 'Müşteri paketi iptal ederse iade nasıl hesaplanır?',
    lead: 'Seans paketi yarıda kalınca ne yapmalı: süreler, örnek hesap ve hazır kural metni.',
    answer:
      '“Paket iadesi yoktur” yazmak müşterinin kanundan doğan haklarını kaldırmaz. Kullanılan seansların bedelini ayırıp kalanını iade etmek en az tartışma çıkaran yoldur. Hesabı paketi satarken yazın; kanunda seans paketine özel bir hesap yoktur.',
    published: '2026-12-28',
    updated: '2026-12-28',
  },
  campaigns: {
    slug: 'kampanya-mesaji-iys',
    name: 'Kampanya mesajı ve İYS',
    icon: Megaphone,
    summary: 'Hangi mesaj için izin gerekir, izin nasıl alınır ve İYS kaydı nasıl yapılır.',
    metaTitle: 'Kampanya mesajı ve İYS: salonlar için kurallar · OMVILA',
    metaDescription:
      'Salonunuzdan indirim ve kutlama mesajı göndermek için izin nasıl alınır, İYS kaydı nasıl yapılır? Hazır izin metni ve örnek kampanya mesajıyla.',
    title: 'Kampanya mesajı ve İYS: salonlar için kurallar',
    lead: 'İndirim, kutlama ve duyuru mesajı göndermeden önce bilmeniz gerekenler; hazır izin metniyle.',
    answer:
      'İndirim, kampanya ve kutlama mesajı için müşterinin önceden izni gerekir. Bu mesajları gönderecek işletme, büyüklüğü ne olursa olsun İleti Yönetim Sistemi’ne (İYS) kaydolur ve izinleri üç iş günü içinde oraya işler. Yalnız randevu bilgisi veren mesaj bu kapsamda değildir.',
    published: '2026-12-28',
    updated: '2026-12-28',
  },
} satisfies Record<string, Guide>;

export const guideList: Guide[] = Object.values(guides);

/** Yazı sonundaki "Diğer yazılar": listede sıradaki üç yazı, sondan başa döner. */
export function nextGuides(guide: Guide): Guide[] {
  const at = guideList.findIndex((other) => other.slug === guide.slug);
  return [...guideList.slice(at + 1), ...guideList.slice(0, at)].slice(0, 3);
}

export function guidePath(guide: Guide): string {
  return `/rehber/${guide.slug}/`;
}

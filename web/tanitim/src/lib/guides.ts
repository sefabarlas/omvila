import {
  Banknote,
  CalendarCheck,
  CalendarX2,
  ClipboardList,
  Flower2,
  Megaphone,
  MessageSquare,
  Salad,
  Scissors,
  Sparkles,
  Star,
  Tag,
  Undo2,
  Wallet,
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
  cashBook: {
    slug: 'gunluk-kasa-defteri',
    name: 'Günlük kasa defteri',
    icon: Wallet,
    summary: 'Devri, gün sonu farkını ve ayın gelir giderini hesaplayan ücretsiz Excel şablonu.',
    metaTitle: 'Günlük kasa defteri: ücretsiz Excel şablonu · OMVILA',
    metaDescription:
      'Kuaför, berber ve güzellik salonu için ücretsiz günlük kasa defteri Excel şablonu. Devri ve gün sonu farkını hesaplar, ayın gelir giderini toplar.',
    title: 'Günlük kasa defteri: Excel şablonu ve gün sonu sayımı',
    lead: 'Kuaför, berber ve güzellik salonu için: kasaya ne girdi, ne çıktı, akşam ne kadar olmalı.',
    answer:
      'Kasa defterine paranın girdiği ve çıktığı her işlem ayrı satır yazılır: tarih, kalem, ödeme yöntemi, tutar. Akşam devir ile nakit girişi toplayıp nakit çıkışı düşersiniz; çıkan tutar kasada saydığınız parayla aynı olmalıdır. Hazır Excel şablonu bunu kendisi hesaplar.',
    published: '2026-12-29',
    updated: '2026-12-29',
  },
  reviews: {
    slug: 'google-yorum-isteme',
    name: 'Google’da yorum istemek',
    icon: Star,
    summary: 'Yorum bağlantısı ve QR kodu, hazır istek mesajları, kötü yoruma cevap örnekleri.',
    metaTitle: 'Müşteriden Google yorumu nasıl istenir? · OMVILA',
    metaDescription:
      'Google yorum bağlantısı ve QR kodu nasıl alınır, müşteriden nasıl istenir? Hazır mesajlar, Google’ın yasakları ve kötü yoruma cevap örnekleri.',
    title: 'Müşteriden Google yorumu nasıl istenir?',
    lead: 'Bağlantıyı alma adımları, kopyalayıp kullanabileceğiniz mesajlar ve uymanız gereken kurallar.',
    answer:
      'İşletme Profilinizden yorum bağlantısını veya QR kodunu alın, işlem biter bitmez her müşteriden aynı cümleyle isteyin. Karşılığında indirim veya hediye vermeyin, “beş yıldız verin” demeyin; Google ikisini de yasaklar ve yorumları kaldırabilir.',
    published: '2026-12-29',
    updated: '2026-12-29',
  },
  openMassage: {
    slug: 'masaj-salonu-acmak',
    name: 'Masaj salonu ve spa açmak',
    icon: Flower2,
    summary:
      'Ruhsat, sorumlu müdür, oda ölçüleri, yasaklar ve spa için yeni Sağlık Bakanlığı kuralı.',
    metaTitle: 'Masaj salonu açmak: belge, ruhsat ve şartlar · OMVILA',
    metaDescription:
      'Masaj salonu ve spa açmak için sorumlu müdür, belge, oda ölçüleri ve ruhsat şartları; yapılamayan işlemler ve büyük spalar için yeni kural.',
    title: 'Masaj salonu ve spa nasıl açılır? Belge ve şartlar',
    lead: 'Yeri tutmadan önce bilmeniz gereken belge, ölçü ve izinler; en çok atlanan yükümlülükler.',
    answer:
      'Masaj salonu belediyeden alınan işyeri açma ruhsatıyla açılır. Belgeli bir sorumlu müdür, en az 15 metrekare bekleme salonu ve her biri en az 6 metrekare, duşu ve tuvaleti olan uygulama odaları gerekir. Tedavi amaçlı masaj yapılamaz, 18 yaşından küçüğe hizmet verilemez.',
    published: '2026-12-29',
    updated: '2026-12-29',
  },
  openDietitian: {
    slug: 'diyetisyen-ofisi-acmak',
    name: 'Diyetisyen ofisi açmak',
    icon: Salad,
    summary:
      'İl sağlık müdürlüğü ruhsatı, oda ölçüleri, zorunlu donanım, tabela ve tanıtım kuralları.',
    metaTitle: 'Diyetisyen ofisi açmak: ruhsat ve şartlar · OMVILA',
    metaDescription:
      'Diyetisyen ofisi açmak için il sağlık müdürlüğü ruhsatı, oda ölçüleri, zorunlu donanım ve süreler; tabela, tanıtım ve online görüşme kuralları.',
    title: 'Diyetisyen ofisi nasıl açılır? Ruhsat ve şartlar',
    lead: 'Kira sözleşmesinden ilk danışana kadar: ruhsat başvurusu, ofis ölçüleri, tabela ve tanıtımda uyulacak kurallar.',
    answer:
      'Diyetisyen ofisi, il sağlık müdürlüğünden alınan ruhsatla açılır; mevzuattaki adı sağlık meslek hizmet birimidir. En az 10 metrekare lavabolu uygulama odası, 8 metrekare bekleme salonu ve engelli kullanımına uygun tuvalet gerekir. Ruhsatı diyetisyen kendi adına alır, şirket adına açılamaz.',
    published: '2026-12-29',
    updated: '2026-12-29',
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

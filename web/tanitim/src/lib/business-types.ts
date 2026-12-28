import {
  Banknote,
  Bell,
  CalendarCheck,
  Clock,
  Package,
  RefreshCw,
  ShieldCheck,
  Smartphone,
  Users,
} from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import type { FaqItem } from '@/components/Faq';
import { reminderText, site } from './site';

export interface BusinessType {
  slug: string;
  name: string;
  metaTitle: string;
  metaDescription: string;
  title: string;
  lead: string;
  /** Kurulumdaki hazır hizmet listesinden örnekler (api ServiceTemplates). */
  services: { name: string; minutes: number }[];
  dayTitle: string;
  day: { icon: LucideIcon; problem: string; title: string; text: string }[];
  /** Kapora bölümü yerine kapıda sıra gösterilir (Berber.png). */
  showsQueue?: boolean;
  questions: FaqItem[];
}

const noApp = (who: string): FaqItem => ({
  question: `${who} uygulama indirmek zorunda mı?`,
  answer:
    'Hayır. Bağlantınızı açar, telefonuna gelen kodla randevu alır; üyelik ve şifre istenmez.',
});

/** İşletme türü sayfaları; sıra alt bilgideki sıradır. Süreler site.json'dan. */
export const businessTypes = {
  kuafor: {
    slug: 'kuafor',
    name: 'Kuaför',
    metaTitle: 'Kuaför randevu programı · OMVILA',
    metaDescription:
      'Kuaförler için online randevu, ekip takvimi, hatırlatma ve kapora takibi. Boya beklerken uzmanınız başka müşteri alır, dip boyası gelen müşteri listede görünür.',
    title: 'Kuaförler için online randevu',
    lead: 'Boya, kesim ve fön aynı güne sığar. Müşteriniz bağlantınızdan hizmetini, uzmanını ve saatini seçer; siz telefona koşmazsınız.',
    services: [
      { name: 'Kadın saç kesimi', minutes: 45 },
      { name: 'Fön', minutes: 30 },
      { name: 'Dip boya', minutes: 90 },
      { name: 'Balyaj', minutes: 180 },
      { name: 'Keratin bakımı', minutes: 120 },
      { name: 'Gelin saçı', minutes: 120 },
    ],
    dayTitle: 'Koltuk dolu, defter karışmaz',
    day: [
      {
        icon: Clock,
        problem: 'Boya beklerken zaman boşa gider.',
        title: 'Bekleme süresine başka müşteri alırsınız',
        text: 'Hizmeti aşamalara bölersiniz: uygulama, bekleme, yıkama ve fön. Bekleme aşamasında uzmanınız başka müşteriye müsait görünür.',
      },
      {
        icon: CalendarCheck,
        problem: 'Kesim bir yerde, fön başka yerde yazılıdır.',
        title: 'İki hizmet tek randevuda',
        text: 'Müşteri birden çok hizmeti birlikte seçer; saatler art arda, isterse aynı kişiden planlanır.',
      },
      {
        icon: RefreshCw,
        problem: 'Dip boyası gelen müşteri aramaz.',
        title: 'Zamanı geçen müşteriyi görürsünüz',
        text: 'Tekrar zamanı listesi, alıştığı aralığı geçiren müşterilerinizi gösterir. Kimi arayacağınızı bilirsiniz.',
      },
    ],
    questions: [
      {
        question: 'Her uzmanın hizmeti ve saati ayrı olabilir mi?',
        answer:
          'Evet. Her personelin verdiği hizmetleri, çalışma saatlerini ve izinlerini ayrı girersiniz; müşteri yalnız uygun saatleri görür.',
      },
      {
        question: 'Balyaj gibi uzun işlemlerden kapora isteyebilir miyim?',
        answer:
          'Evet. Kaporayı hizmet bazında açar, tutar ya da yüzde olarak yazarsınız. Havale doğrudan sizin hesabınıza gelir.',
      },
      noApp('Müşterilerim'),
    ],
  },
  berber: {
    slug: 'berber',
    name: 'Berber',
    metaTitle: 'Berber randevu programı · OMVILA',
    metaDescription:
      'Berberler için online randevu ve kapıda sıra aynı takvimde. Müşteri bağlantınızdan saatini seçer, randevusuz gelen sırasını bilir.',
    title: 'Berberler için online randevu',
    lead: 'Randevulu müşteri saatinde, kapıdan gelen sırasında oturur. Elinizde makas varken telefona bakmanız gerekmez.',
    services: [
      { name: 'Saç kesimi', minutes: 30 },
      { name: 'Saç ve sakal', minutes: 45 },
      { name: 'Sakal tıraşı', minutes: 20 },
      { name: 'Çocuk saç kesimi', minutes: 20 },
      { name: 'Cilt temizliği', minutes: 30 },
      { name: 'Damat tıraşı', minutes: 90 },
    ],
    dayTitle: 'Randevu da sıra da aynı takvimde',
    day: [
      {
        icon: Users,
        problem: 'Kapıdan giren ne kadar bekleyeceğini sorar.',
        title: 'Kapıda sıra',
        text: 'Müşteriyi sıraya eklersiniz; numarası ve tahmini bekleme süresi görünür. Sırası gelince tek dokunuşla randevuya çevirirsiniz.',
      },
      {
        icon: Smartphone,
        problem: 'Tıraşın ortasında telefon çalar.',
        title: 'Müşteri saatini kendi seçer',
        text: 'Bağlantınızı Instagram’a koyar, QR kodu aynanın yanına asarsınız. Müşteri uygulama indirmeden randevu alır.',
      },
      {
        icon: Bell,
        problem: 'Cumartesi saati alan gelmez.',
        title: 'Hatırlatma ve kapora',
        text: 'Randevudan önce hatırlatma gider. Daha önce gelmeyenden kapora istenir; saat boşalırsa bekleyene teklif edilir.',
      },
    ],
    showsQueue: true,
    questions: [
      {
        question: 'Yalnız çalışıyorum, bana uygun mu?',
        answer:
          'Evet. Tekil plan bir personel içindir; online randevu, kapora ve bekleme listesi bu planda da vardır.',
      },
      {
        question: 'Randevusuz çalışmaya devam edebilir miyim?',
        answer:
          'Evet. Kapıdan gelenleri sıraya eklersiniz; randevular ve sıra aynı takvimde görünür.',
      },
      noApp('Müşterilerim'),
    ],
  },
  'guzellik-merkezi': {
    slug: 'guzellik-merkezi',
    name: 'Güzellik salonu',
    metaTitle: 'Güzellik salonu randevu programı · OMVILA',
    metaDescription:
      'Güzellik salonları için online randevu, paket ve seans takibi, hatırlatma ve kapora. Kalan seansı siz de müşteriniz de görür.',
    title: 'Güzellik salonları için online randevu',
    lead: 'Cilt bakımından ipek kirpiğe her hizmet kendi süresiyle takvime oturur. Seans paketlerini defterden değil, müşteri kartından izlersiniz.',
    services: [
      { name: 'Klasik cilt bakımı', minutes: 60 },
      { name: 'Tüm bacak ağda', minutes: 45 },
      { name: 'Kaş tasarımı', minutes: 30 },
      { name: 'Kirpik lifting', minutes: 60 },
      { name: 'İpek kirpik', minutes: 120 },
      { name: 'Gelin makyajı', minutes: 120 },
    ],
    dayTitle: 'Seanslar sayılır, saatler boş kalmaz',
    day: [
      {
        icon: Package,
        problem: 'Kaç seans kaldığı deftere bakılarak bulunur.',
        title: 'Paket ve seans takibi',
        text: 'Paketi satarsınız, her randevuda seans kendiliğinden düşer. Kalan seansı siz de müşteriniz de görür.',
      },
      {
        icon: Banknote,
        problem: 'İki saatlik işleme gelinmez.',
        title: 'Uzun işlemden kapora',
        text: 'Kaporayı yalnız istediğiniz hizmetlerde açarsınız. Havale doğrudan sizin hesabınıza gelir.',
      },
      {
        icon: Clock,
        problem: 'İşlem biter, hazırlık süresi hesaba katılmaz.',
        title: 'Araya temizlik payı',
        text: 'Hizmete tampon süre eklersiniz; sonraki müşteri siz hazır olunca başlar.',
      },
    ],
    questions: [
      {
        question: 'Paketi olan müşteri online randevu alabilir mi?',
        answer: 'Evet. Paketteki hizmeti seçince seansı ayrılır, ayrıca kapora istenmez.',
      },
      {
        question: 'Personelim müşteri telefonlarını görür mü?',
        answer:
          'Personel telefonu maskeli görür. Tam numarayı işletme sahibi ve şube yöneticisi görür.',
      },
      noApp('Müşterilerim'),
    ],
  },
  'spa-masaj': {
    slug: 'spa-masaj',
    name: 'Spa ve masaj',
    metaTitle: 'Spa ve masaj salonu randevu programı · OMVILA',
    metaDescription:
      'Spa ve masaj salonları için online randevu. Kapora doğrudan IBAN’ınıza gelir, iptal olan saat bekleyen müşteriye teklif edilir.',
    title: 'Spa ve masaj salonları için online randevu',
    lead: 'Seanslar uzun, boş kalan saat pahalıdır. Müşteriniz masajını ve saatini kendi seçer; iptal olan saat bekleyene teklif edilir.',
    services: [
      { name: 'Klasik masaj', minutes: 60 },
      { name: 'Aromaterapi masajı', minutes: 60 },
      { name: 'Sıcak taş masajı', minutes: 75 },
      { name: 'Refleksoloji', minutes: 45 },
      { name: 'Kese köpük', minutes: 45 },
      { name: 'Hamam ve masaj paketi', minutes: 105 },
    ],
    dayTitle: 'Uzun seans, boşa geçmeyen saat',
    day: [
      {
        icon: Banknote,
        problem: 'Bir saatlik seansa gelinmez.',
        title: 'Kapora sizin hesabınıza',
        text: 'Kaporayı hizmet bazında istersiniz. Müşteri açıklama koduyla IBAN’ınıza havale eder, siz “Kapora geldi” dersiniz.',
      },
      {
        icon: CalendarCheck,
        problem: 'Son dakika iptali yerine kimse bulunmaz.',
        title: 'Boşalan saat bekleyene gider',
        text: `Saat bekleme listesindeki müşteriye teklif edilir ve ${String(site.waitlistOfferHoldMinutes)} dakika onun için tutulur.`,
      },
      {
        icon: Clock,
        problem: 'Seanslar arasında hazırlık gerekir.',
        title: 'Araya hazırlık payı',
        text: 'Hizmete tampon süre eklersiniz; takvim iki seansı üst üste dayamaz.',
      },
    ],
    questions: [
      {
        question: 'Seans paketi satabilir miyim?',
        answer:
          'Evet. Paketi tanımlar, müşteriye satarsınız; her randevuda bir seans düşer. Geçerlilik süresini siz belirlersiniz.',
      },
      {
        question: 'Müşteri terapistini seçebilir mi?',
        answer: 'Evet. İsteyen kişiyi seçer, isteyen “Fark etmez” der ve uygun ilk saati görür.',
      },
      noApp('Müşterilerim'),
    ],
  },
  diyetisyen: {
    slug: 'diyetisyen',
    name: 'Diyetisyen',
    metaTitle: 'Diyetisyen randevu programı · OMVILA',
    metaDescription:
      'Diyetisyenler için online randevu, hatırlatma ve görüşme paketleri. Danışanınız saatini kendi seçer; sağlık bilgisi tutulmaz.',
    title: 'Diyetisyenler için online randevu',
    lead: 'İlk görüşme, kontrol ve online görüşme aynı takvimde. Danışanınız saatini kendi seçer, hatırlatması kendiliğinden gider.',
    services: [
      { name: 'İlk görüşme', minutes: 60 },
      { name: 'Kontrol görüşmesi', minutes: 30 },
      { name: 'Online görüşme', minutes: 30 },
      { name: 'Sporcu beslenmesi görüşmesi', minutes: 45 },
      { name: 'Çocuk beslenmesi görüşmesi', minutes: 45 },
    ],
    dayTitle: 'Görüşmeler düzenli, takvim sakin',
    day: [
      {
        icon: Bell,
        problem: 'Danışan kontrol gününü unutur.',
        title: 'Hatırlatma kendiliğinden gider',
        text: `Randevudan ${reminderText()} önce mesaj gider. Uygulamayı kullanan danışana bildirim olarak, ücretsiz.`,
      },
      {
        icon: Package,
        problem: 'Kaç görüşme kaldığı mesajlardan aranır.',
        title: 'Görüşme paketleri',
        text: 'Paketi bir kez satarsınız; her randevuda bir görüşme düşer. Kalan sayıyı danışanınız da görür.',
      },
      {
        icon: ShieldCheck,
        problem: 'Randevu defteri özel bilgiyle dolar.',
        title: 'Randevu kaydı, sağlık kaydı değil',
        text: 'OMVILA’da sağlık bilgisi tutulmaz. Ad, telefon ve randevu yeterlidir; doğum tarihi yerine yalnız doğum yılı istenir.',
      },
    ],
    questions: [
      {
        question: 'Danışanımın sağlık bilgisini OMVILA’ya yazabilir miyim?',
        answer:
          'Hayır. OMVILA bir randevu ve işletme yönetimi programıdır; sağlık bilgisi için alan yoktur ve notlara da yazılmaması gerekir.',
      },
      {
        question: 'Online görüşme bağlantısını OMVILA mı oluşturur?',
        answer:
          'Hayır. OMVILA görüşmenin saatini tutar ve hatırlatır; görüşmeyi kullandığınız uygulamadan siz yaparsınız.',
      },
      noApp('Danışanlarım'),
    ],
  },
  'dovme-piercing': {
    slug: 'dovme-piercing',
    name: 'Dövme ve piercing',
    metaTitle: 'Dövme ve piercing stüdyosu randevu programı · OMVILA',
    metaDescription:
      'Dövme ve piercing stüdyoları için online randevu. Her seans kendi süresiyle takvime oturur, uzun seansın kaporası doğrudan sizin hesabınıza gelir.',
    title: 'Dövme ve piercing stüdyoları için online randevu',
    lead: 'Küçük dövme bir saat, büyük iş bütün gün sürer. Her seans kendi süresiyle takvime oturur, müşteriniz saatini seçer.',
    services: [
      { name: 'Küçük dövme', minutes: 60 },
      { name: 'Orta boy dövme', minutes: 180 },
      { name: 'Tam gün seans', minutes: 420 },
      { name: 'Kapatma dövmesi', minutes: 240 },
      { name: 'Tasarım görüşmesi', minutes: 30 },
      { name: 'Kulak piercing', minutes: 30 },
    ],
    dayTitle: 'Uzun seans, boşa geçmeyen gün',
    day: [
      {
        icon: Banknote,
        problem: 'Bütün gün ayrılır, müşteri gelmez.',
        title: 'Uzun seanstan kapora',
        text: 'Kaporayı yalnız istediğiniz hizmetlerde açarsınız. Havale doğrudan sizin hesabınıza gelir.',
      },
      {
        icon: CalendarCheck,
        problem: 'Tasarım günlerce mesajla konuşulur.',
        title: 'Önce tasarım görüşmesi',
        text: 'Görüşmeyi ayrı bir hizmet olarak açarsınız. Müşteri önce görüşmeye gelir, seansa birlikte karar verirsiniz.',
      },
      {
        icon: Clock,
        problem: 'Masanın hazırlığı hesaba katılmaz.',
        title: 'Araya hazırlık payı',
        text: 'Hizmete tampon süre eklersiniz; sonraki müşteri siz hazır olunca başlar.',
      },
    ],
    questions: [
      {
        question: 'Çalışmalarımı sayfamda gösterebilir miyim?',
        answer: `Evet. Rezervasyon sayfanıza en fazla ${String(site.galleryPhotosMax)} fotoğraf eklersiniz. Yüzü görünen kişilerden önce onay almanız gerekir.`,
      },
      {
        question: 'Her sanatçının takvimi ayrı olabilir mi?',
        answer:
          'Evet. Her sanatçının verdiği hizmetleri, çalışma saatlerini ve izinlerini ayrı girersiniz; müşteri yalnız uygun saatleri görür.',
      },
      noApp('Müşterilerim'),
    ],
  },
  'pet-kuaforu': {
    slug: 'pet-kuaforu',
    name: 'Pet kuaförü',
    metaTitle: 'Pet kuaförü randevu programı · OMVILA',
    metaDescription:
      'Pet kuaförleri için online randevu. Tıraş, banyo ve tırnak kesimi aynı takvimde; her ırka kendi süresi, hatırlatma ve tekrar zamanı listesi.',
    title: 'Pet kuaförleri için online randevu',
    lead: 'Tıraş, banyo ve tırnak kesimi aynı takvimde. Müşteriniz hizmetini ve saatini kendi seçer; köpek masadayken telefona koşmazsınız.',
    services: [
      { name: 'Küçük ırk tıraş ve banyo', minutes: 90 },
      { name: 'Orta ırk tıraş ve banyo', minutes: 120 },
      { name: 'Büyük ırk tıraş ve banyo', minutes: 180 },
      { name: 'Banyo ve fön', minutes: 60 },
      { name: 'Kedi tıraşı', minutes: 60 },
      { name: 'Tırnak kesimi', minutes: 15 },
    ],
    dayTitle: 'Masa dolu, sıra karışmaz',
    day: [
      {
        icon: Clock,
        problem: 'Büyük ırk da küçük ırk da aynı süreye yazılır.',
        title: 'Her ırka kendi süresi',
        text: 'Küçük, orta ve büyük ırkı ayrı hizmet olarak açar, süresini ve fiyatını ayrı yazarsınız.',
      },
      {
        icon: RefreshCw,
        problem: 'Tıraş zamanı gelen müşteri aramaz.',
        title: 'Zamanı geçen müşteriyi görürsünüz',
        text: 'Tekrar zamanı listesi, alıştığı aralığı geçiren müşterilerinizi gösterir. Kimi arayacağınızı bilirsiniz.',
      },
      {
        icon: Bell,
        problem: 'Müşteri randevusunu unutur, masa boş kalır.',
        title: 'Hatırlatma kendiliğinden gider',
        text: `Randevudan ${reminderText()} önce mesaj gider. Uygulamayı kullanana bildirim olarak, ücretsiz.`,
      },
    ],
    questions: [
      {
        question: 'Hayvanın adını ve ırkını nereye yazarım?',
        answer:
          'Ayrı bir evcil hayvan kaydı yoktur. Müşteri randevu alırken not yazabilir, siz de randevuya kendi notunuzu eklersiniz.',
      },
      {
        question: 'Kedilere başka, köpeklere başka biri bakabilir mi?',
        answer:
          'Evet. Her personelin verdiği hizmetleri ayrı seçersiniz; müşteri yalnız o hizmeti veren kişileri görür.',
      },
      noApp('Müşterilerim'),
    ],
  },
  'kisisel-antrenor': {
    slug: 'kisisel-antrenor',
    name: 'Kişisel antrenör',
    metaTitle: 'Kişisel antrenör randevu programı · OMVILA',
    metaDescription:
      'Kişisel antrenörler, birebir pilates ve yoga eğitmenleri için online randevu, ders paketi ve haftalık tekrar. Danışanınız saatini kendi seçer.',
    title: 'Kişisel antrenörler için online randevu',
    lead: 'Antrenman, birebir pilates ve birebir yoga aynı takvimde. Danışanınız saatini kendi seçer, kalan dersini kendi görür.',
    services: [
      { name: 'Tanışma ve hedef görüşmesi', minutes: 30 },
      { name: 'Kişisel antrenman', minutes: 60 },
      { name: 'Birebir reformer pilates', minutes: 50 },
      { name: 'Birebir mat pilates', minutes: 50 },
      { name: 'Birebir yoga', minutes: 60 },
      { name: 'Online antrenman', minutes: 45 },
    ],
    dayTitle: 'Dersler sayılır, saatler yerinde kalır',
    day: [
      {
        icon: Package,
        problem: 'Kaç ders kaldığı mesajlardan aranır.',
        title: 'Ders paketleri',
        text: 'Paketi bir kez satarsınız; her randevuda bir ders düşer. Kalan sayıyı danışanınız da görür.',
      },
      {
        icon: RefreshCw,
        problem: 'Her hafta aynı saat yeniden yazılır.',
        title: 'Haftalık saat bir kez yazılır',
        text: 'Panelde randevuyu her hafta tekrarlarsınız. İlk üç ay hemen oluşur, sonrası kendiliğinden eklenir.',
      },
      {
        icon: CalendarCheck,
        problem: 'Son dakika iptali boş saat bırakır.',
        title: 'Boşalan saat bekleyene gider',
        text: `Saat bekleme listesindeki kişiye teklif edilir ve ${String(site.waitlistOfferHoldMinutes)} dakika onun için tutulur.`,
      },
    ],
    questions: [
      {
        question: 'Grup dersi için kullanabilir miyim?',
        answer:
          'OMVILA’da her randevu tek kişiliktir. Birebir dersler için uygundur; aynı saate birden çok kişinin yazıldığı grup dersi açılmaz.',
      },
      {
        question: 'Danışanımın kilosunu ve ölçülerini yazabilir miyim?',
        answer:
          'Hayır. OMVILA’da sağlık bilgisi için alan yoktur ve notlara da yazılmaması gerekir. Ad, telefon ve randevu yeterlidir.',
      },
      noApp('Danışanlarım'),
    ],
  },
  'ozel-ders': {
    slug: 'ozel-ders',
    name: 'Özel ders',
    metaTitle: 'Özel ders randevu programı · OMVILA',
    metaDescription:
      'Özel ders verenler için online randevu, haftalık ders programı ve ders paketi. Veli ya da yetişkin öğrenci saatini kendi seçer.',
    title: 'Özel ders verenler için online randevu',
    lead: 'Matematik, İngilizce ya da piyano: her dersin süresi belli, haftanız tek ekranda. Veli ya da yetişkin öğrenci saatini kendi seçer.',
    services: [
      { name: 'Matematik dersi', minutes: 60 },
      { name: 'Sınav hazırlık dersi', minutes: 90 },
      { name: 'İngilizce dersi', minutes: 60 },
      { name: 'Konuşma pratiği', minutes: 45 },
      { name: 'Piyano dersi', minutes: 45 },
      { name: 'Seviye belirleme', minutes: 30 },
    ],
    dayTitle: 'Haftalık program bir kez kurulur',
    day: [
      {
        icon: RefreshCw,
        problem: 'Aynı ders her hafta yeniden yazılır.',
        title: 'Haftalık ders bir kez yazılır',
        text: 'Panelde randevuyu her hafta tekrarlarsınız. İlk üç ay hemen oluşur, sonrası kendiliğinden eklenir.',
      },
      {
        icon: Package,
        problem: 'Kaç dersin ödendiği unutulur.',
        title: 'Ders paketleri',
        text: 'Paketi bir kez satarsınız; her randevuda bir ders düşer. Kalan sayıyı veli de görür.',
      },
      {
        icon: Bell,
        problem: 'Ders günü karışır, kapıda kimse olmaz.',
        title: 'Hatırlatma kendiliğinden gider',
        text: `Randevudan ${reminderText()} önce mesaj gider. Uygulamayı kullanana bildirim olarak, ücretsiz.`,
      },
    ],
    questions: [
      {
        question: '18 yaşından küçük öğrenci için randevuyu kim alır?',
        answer: 'Velisi, kendi adı ve telefonuyla alır. Öğrenci için ayrı kayıt açılmaz.',
      },
      {
        question: 'Online ders bağlantısını OMVILA mı oluşturur?',
        answer:
          'Hayır. OMVILA dersin saatini tutar ve hatırlatır; görüntülü görüşmeyi kullandığınız uygulamadan siz yaparsınız.',
      },
      noApp('Veliler'),
    ],
  },
  'fotograf-studyosu': {
    slug: 'fotograf-studyosu',
    name: 'Fotoğraf stüdyosu',
    metaTitle: 'Fotoğraf stüdyosu randevu programı · OMVILA',
    metaDescription:
      'Fotoğraf stüdyoları için online randevu. Her çekim kendi süresiyle takvime oturur, uzun çekimin kaporası doğrudan sizin hesabınıza gelir.',
    title: 'Fotoğraf stüdyoları için online randevu',
    lead: 'Vesikalık on beş dakika, yenidoğan çekimi üç saat. Her çekim kendi süresiyle takvime oturur, müşteriniz saatini kendi seçer.',
    services: [
      { name: 'Portre çekimi', minutes: 60 },
      { name: 'Vesikalık ve biyometrik', minutes: 15 },
      { name: 'Aile çekimi', minutes: 90 },
      { name: 'Yenidoğan çekimi', minutes: 180 },
      { name: 'Hamile çekimi', minutes: 90 },
      { name: 'Ürün çekimi', minutes: 120 },
    ],
    dayTitle: 'Stüdyo hazır, çekim saatinde',
    day: [
      {
        icon: Banknote,
        problem: 'Üç saatlik çekime gelinmez.',
        title: 'Uzun çekimden kapora',
        text: 'Kaporayı yalnız istediğiniz çekimlerde açarsınız. Havale doğrudan sizin hesabınıza gelir.',
      },
      {
        icon: Clock,
        problem: 'Fon değişirken sıradaki müşteri bekler.',
        title: 'Araya hazırlık payı',
        text: 'Çekime tampon süre eklersiniz; sonraki müşteri stüdyo hazır olunca başlar.',
      },
      {
        icon: CalendarCheck,
        problem: 'Fotoğraf seçimi için ayrıca yazışılır.',
        title: 'Seçim de takvimde',
        text: 'Çekim öncesi görüşmeyi ve fotoğraf seçimini ayrı hizmet olarak açarsınız. Müşteri onların saatini de kendi alır.',
      },
    ],
    questions: [
      {
        question: 'Örnek çekimlerimi sayfamda gösterebilir miyim?',
        answer: `Evet. Rezervasyon sayfanıza en fazla ${String(site.galleryPhotosMax)} fotoğraf eklersiniz. Yüzü görünen kişilerden önce onay almanız gerekir.`,
      },
      {
        question: 'Fotoğrafları müşteriye OMVILA’dan teslim edebilir miyim?',
        answer:
          'Hayır. OMVILA çekimin saatini, kaporasını ve ödeme kaydını tutar; fotoğrafları kendi yönteminizle teslim edersiniz.',
      },
      noApp('Müşterilerim'),
    ],
  },
  danismanlik: {
    slug: 'danismanlik',
    name: 'Danışmanlık ve koçluk',
    metaTitle: 'Danışmanlık ve koçluk randevu programı · OMVILA',
    metaDescription:
      'Danışmanlar ve koçlar için online randevu, hatırlatma ve görüşme paketleri. Danışanınız uygun saati kendi seçer, yazışma azalır.',
    title: 'Danışmanlar ve koçlar için online randevu',
    lead: 'Tanışma, danışmanlık ve online görüşme aynı takvimde. Danışanınız uygun saati kendi seçer, hatırlatması kendiliğinden gider.',
    services: [
      { name: 'Tanışma görüşmesi', minutes: 30 },
      { name: 'Danışmanlık görüşmesi', minutes: 60 },
      { name: 'Online görüşme', minutes: 45 },
      { name: 'Kariyer koçluğu', minutes: 60 },
      { name: 'Yaşam koçluğu', minutes: 60 },
      { name: 'Öğrenci koçluğu', minutes: 45 },
    ],
    dayTitle: 'Yazışma azalır, görüşme başlar',
    day: [
      {
        icon: Smartphone,
        problem: 'Uygun saat için günlerce yazışılır.',
        title: 'Danışan saatini kendi seçer',
        text: 'Bağlantınızı e-posta imzanıza ya da profilinize koyarsınız. Danışan yalnız uygun saatleri görür ve birini seçer.',
      },
      {
        icon: Package,
        problem: 'Kaç görüşme kaldığı mesajlardan aranır.',
        title: 'Görüşme paketleri',
        text: 'Paketi bir kez satarsınız; her randevuda bir görüşme düşer. Kalan sayıyı danışanınız da görür.',
      },
      {
        icon: Bell,
        problem: 'Görüşme günü unutulur.',
        title: 'Hatırlatma kendiliğinden gider',
        text: `Randevudan ${reminderText()} önce mesaj gider. Uygulamayı kullanana bildirim olarak, ücretsiz.`,
      },
    ],
    questions: [
      {
        question: 'Görüşmede konuşulanları OMVILA’ya yazabilir miyim?',
        answer:
          'Hayır. OMVILA randevunun saatini ve ödeme kaydını tutar. Görüşmenin içeriği ve sağlık bilgisi için alan yoktur, notlara da yazılmaması gerekir.',
      },
      {
        question: 'Online görüşme bağlantısını OMVILA mı oluşturur?',
        answer:
          'Hayır. OMVILA görüşmenin saatini tutar ve hatırlatır; görüntülü görüşmeyi kullandığınız uygulamadan siz yaparsınız.',
      },
      noApp('Danışanlarım'),
    ],
  },
} satisfies Record<string, BusinessType>;

export const businessTypeList: BusinessType[] = Object.values(businessTypes);

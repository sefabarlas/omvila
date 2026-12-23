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
} satisfies Record<string, BusinessType>;

export const businessTypeList: BusinessType[] = Object.values(businessTypes);

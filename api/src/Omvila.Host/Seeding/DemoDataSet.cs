using NodaTime;
using Omvila.Modules.Scheduling.DemoData;
using Omvila.Modules.Tenancy.DemoData;
using Omvila.SharedKernel;

namespace Omvila.Host.Seeding;

/// <summary>
/// Demo verisinin içeriği (acik-sorular.md T-74): tasarım ekranlarındaki salon, personel, hizmet ve müşteri adları
/// (Takvim, GenelBakis, Personel, Hizmetler, Musteriler). Bu sınıf örnek veridir, ürün kuralı değildir: fiyat ve süreler
/// tasarımdaki örneklerdir, gerçek kişi yoktur. Telefonlar ayrılmış demo aralığındadır: personel +90 555 000 00xx,
/// müşteriler +90 555 001 00xx.
/// </summary>
internal static class DemoDataSet
{
    public const string BusinessName = "Kuaför Defne";
    public const string IndustryCode = "hair_salon";

    /// <summary>Rezervasyon sayfası bağlantı adı (işletme adından türer; başka markada alınmışsa seed durur).</summary>
    public const string Slug = "kuafor-defne";

    public const string OwnerName = "Defne Kaya";
    public const string OwnerTitle = "Kurucu · kuaför";

    /// <summary>Onay yanıt süresi: izinli en uzun değer (BrandSettingsRules: 30, 60, 120, 240); talepler demoda daha uzun bekler.</summary>
    public const int ApprovalTimeoutMinutes = 240;

    /// <summary>Hedef SMS kontör bakiyesi (LowCreditThreshold üstünde: "Kontör az" şeridi çıkmaz).</summary>
    public const int SmsCredits = 1000;

    /// <summary>Randevu penceresi: bugünden önceki ve sonraki gün sayısı.</summary>
    public const int DaysBack = 14;
    public const int DaysAhead = 14;

    /// <summary>Onay bekleyen talepler personelin yarından sonraki ilk bu kadar çalışma gününe yazılır (Defne ve Zeynep: 4 talep).</summary>
    public const int PendingDays = 2;

    public static readonly PhoneNumber OwnerPhone = PhoneNumber.Parse("+905550000001");

    /// <summary>
    /// Kapora hesabı (AyarlarOdeme). IBAN sözleşme örneğindeki uydurma, mod-97 geçerli test IBAN'ıdır; banka adı tasarımdaki
    /// örnek. Havale süresi varsayılan 120 dk: kapora bekleyen demo talepleri seed'den 2 saat sonra otomatik iptal olur (A5).
    /// </summary>
    public static readonly DemoBankAccount BankAccount = new(OwnerName, "Ziraat Bankası", "TR290006400000112345678901", "OMV", 120);

    /// <summary>Kapora politikası (sureler-ve-ayarlar.md § Kapora varsayılanı) ve riskli müşteri eşiği: 2 kez gelmeyen.</summary>
    public const string DepositPolicy = "RiskyCustomersOnly";
    public const int RiskyCustomerNoShowThreshold = 2;

    /// <summary>
    /// Kaporalı demo randevuları, sırasıyla: online randevu alan personelin yarından sonraki ilk <see cref="PendingDays"/> çalışma
    /// gününde günün ikinci randevusu, kaporalı hizmetle ve riskli (2 kez gelmemiş) müşteriyle.
    /// </summary>
    public static readonly IReadOnlyList<DemoAppointmentOutcome> DepositOutcomes =
    [
        DemoAppointmentOutcome.DepositAwaiting, DemoAppointmentOutcome.DepositReported,
        DemoAppointmentOutcome.DepositReceived, DemoAppointmentOutcome.DepositWaived,
    ];

    public static readonly DemoBranch Kadikoy = new(
        "Kadıköy", "Caferağa Mah. Moda Cad. No: 12", "Kadıköy", "İstanbul", Week(IsoDayOfWeek.Monday, IsoDayOfWeek.Saturday, 9, 20));

    public static readonly DemoBranch Nisantasi = new(
        "Nişantaşı", "Teşvikiye Mah. Abdi İpekçi Cad. No: 8", "Şişli", "İstanbul", Week(IsoDayOfWeek.Monday, IsoDayOfWeek.Saturday, 10, 19));

    /// <summary>Personel ekranındaki Defne Kaya saatleri (Pazartesi ve Pazar kapalı, öğle molası).</summary>
    public static readonly IReadOnlyList<DemoHours> OwnerHours =
    [
        .. new[] { IsoDayOfWeek.Tuesday, IsoDayOfWeek.Wednesday, IsoDayOfWeek.Thursday }.SelectMany(d => new[]
        {
            new DemoHours(d, new LocalTime(10, 0), new LocalTime(13, 0)),
            new DemoHours(d, new LocalTime(13, 45), new LocalTime(19, 0)),
        }),
        new DemoHours(IsoDayOfWeek.Friday, new LocalTime(10, 0), new LocalTime(14, 0)),
        new DemoHours(IsoDayOfWeek.Friday, new LocalTime(14, 45), new LocalTime(20, 0)),
        new DemoHours(IsoDayOfWeek.Saturday, new LocalTime(9, 0), new LocalTime(18, 0)),
    ];

    /// <summary>Sahip dışındaki personel. Takvim rengi personel verisidir (sözleşme calendarColor), tasarım tokenı değildir.</summary>
    public static readonly IReadOnlyList<StaffSeed> Staff =
    [
        new("Mert Demir", "Berber", "Staff", "+905550000002", "#B4532A", IsBookableOnline: true, Branch.Kadikoy, Week(IsoDayOfWeek.Monday, IsoDayOfWeek.Saturday, 9, 18)),
        new("Can Yücel", "Kuaför", "Staff", "+905550000003", "#2F5D8A", IsBookableOnline: false, Branch.Kadikoy, Week(IsoDayOfWeek.Monday, IsoDayOfWeek.Saturday, 11, 20)),
        new("Zeynep Aksoy", "Renk ve bakım", "BranchManager", "+905550000004", "#8A6D3B", IsBookableOnline: true, Branch.Nisantasi, Week(IsoDayOfWeek.Monday, IsoDayOfWeek.Saturday, 10, 19)),
    ];

    public static readonly IReadOnlyList<string> Categories = ["Saç", "Renk", "Bakım", "Tırnak"];

    /// <summary>Hizmetler; personel adlarıyla eşlenir. Onay gerektiren hizmetler (Keratin, Balyaj) online talepte Onay bekliyor olur.</summary>
    public static readonly IReadOnlyList<ServiceSeed> Services =
    [
        new("Saç", "Saç kesimi", null, 45, 45000, StartingFrom: false, RequiresApproval: null, ["Defne Kaya", "Mert Demir", "Can Yücel"]),
        new("Saç", "Fön", "Kısa ve orta saç", 30, 25000, StartingFrom: false, RequiresApproval: null, ["Defne Kaya", "Zeynep Aksoy", "Mert Demir"]),
        new("Saç", "Sakal ve kesim", null, 60, 55000, StartingFrom: false, RequiresApproval: null, ["Mert Demir"]),
        new("Renk", "Boya", null, 90, 120000, StartingFrom: false, RequiresApproval: null, ["Defne Kaya", "Zeynep Aksoy", "Can Yücel"]),
        new("Renk", "Dip boya", null, 60, 90000, StartingFrom: false, RequiresApproval: null, ["Defne Kaya", "Zeynep Aksoy"]),
        new("Renk", "Balyaj", "Uzunluğa göre", 150, 250000, StartingFrom: true, RequiresApproval: true, ["Defne Kaya", "Zeynep Aksoy"], DepositPercent: 30),
        new("Bakım", "Saç bakımı", "Keratin maske", 45, 60000, StartingFrom: false, RequiresApproval: null, ["Defne Kaya", "Zeynep Aksoy"]),
        new("Bakım", "Keratin", "Uzunluğa göre", 90, 180000, StartingFrom: true, RequiresApproval: true, ["Defne Kaya", "Zeynep Aksoy"], DepositAmountMinor: 15000),
        new("Tırnak", "Manikür", null, 45, 40000, StartingFrom: false, RequiresApproval: null, ["Zeynep Aksoy", "Can Yücel"]),
        new("Tırnak", "Kaş ve kirpik", null, 30, 35000, StartingFrom: false, RequiresApproval: null, ["Zeynep Aksoy"]),
    ];

    /// <summary>Müşteriler ekranı ve takvimdeki adlar. İlk iki "2 kez gelmedi" olacak müşteridir (Musteriler.png).</summary>
    public static readonly IReadOnlyList<string> Customers =
    [
        "Gizem Arslan", "Ece Koç", "Selin Öztürk", "Derya Şahin", "Pınar Yalçın", "Buse Kaya", "Melis Tunç", "Nur Ateş",
        "Ayşe Yılmaz", "Hande Er", "Kerem Aydın", "Aslı Kurt", "Tuğba Er", "Kaan Polat", "Deniz Acar",
    ];

    /// <summary>
    /// Prim oranları (Personel düzenle; hizmet / satış yüzdesi). Defne Kaya %24 hizmet primi (dilim-05 KK5); satış primi pakete özel
    /// oran yoksa bu orandır.
    /// </summary>
    public static readonly IReadOnlyDictionary<string, (decimal Service, decimal Sale)> Commissions = new Dictionary<string, (decimal, decimal)>(StringComparer.Ordinal)
    {
        ["Defne Kaya"] = (24m, 5m),
        ["Mert Demir"] = (20m, 5m),
        ["Can Yücel"] = (20m, 5m),
        ["Zeynep Aksoy"] = (22m, 5m),
    };

    /// <summary>Sadakat kartı kuralı (C6; dilim-08 § Demo verisi): her 10 tamamlanan randevuda Fön hediye, Tüm hizmetler, süresiz.</summary>
    public const int LoyaltyStampTarget = 10;

    public const string LoyaltyRewardService = "Fön";

    public const string LoyaltyPaperCardReason = "Kâğıt karttan geçiş";

    /// <summary>
    /// Sadakat kartları (müşteri sırası, dönüşümden önceki damga): Pınar Yalçın 7/10; Buse Kaya 3/10 ve bir Fön hakkı. Eksik damgalar
    /// "Kâğıt karttan geçiş" düzeltmesidir.
    /// </summary>
    public static readonly IReadOnlyList<(int Customer, int Stamps)> LoyaltyCards = [(4, 7), (5, 13)];

    /// <summary>
    /// Hediye çekleri (C4; dilim-09 § Demo verisi), Kadıköy'de: müşteri sırası (null = satın alan yok), tutar, geçerlilik, satıştan bu
    /// yana gün, yöntem. Birincisi kullanılmamış (Selin Öztürk aldı), ikincisi bir randevuda <see cref="GiftVoucherRedeemedMinor"/>
    /// kullanılmış, üçüncüsünün süresi geçmiş.
    /// </summary>
    public static readonly IReadOnlyList<GiftVoucherSeed> GiftVouchers =
    [
        new(2, 100000, 365, DaysAgo: 3, "Card"),
        new(null, 150000, 365, DaysAgo: 40, "Cash"),
        new(null, 50000, 180, DaysAgo: 200, "Cash"),
    ];

    /// <summary>İkinci çekten bir randevuda kullanılan tutar (600 ₺).</summary>
    public const long GiftVoucherRedeemedMinor = 60000;

    /// <summary>
    /// Ürünler (C3; dilim-11 § Demo verisi, Urunler.png): ad, ürün markası, barkod, fiyat, satış primi, Kadıköy ve Nişantaşı stok girişi,
    /// arşivde mi. Kadıköy'de Argan bakım yağı tükenir (giriş yok), Mor şampuan sayımdan sonra eşiğe iner; son ürün arşivdedir.
    /// </summary>
    public static readonly IReadOnlyList<ProductSeed> Products =
    [
        new("Onarıcı şampuan 250 ml", "Saflora", "8690000000110", 42000, 10m, Kadikoy: 16, Nisantasi: 6),
        new("Nem maskesi 200 ml", "Lumen", null, 54000, null, Kadikoy: 9, Nisantasi: 4),
        new("Argan bakım yağı 100 ml", "Saflora", null, 69000, null, Kadikoy: 0, Nisantasi: 3),
        new("Isı koruyucu sprey 150 ml", "Lumen", null, 38000, null, Kadikoy: 8, Nisantasi: 5),
        new("Mor şampuan 300 ml", "Lumen", null, 46000, null, Kadikoy: 4, Nisantasi: 2),
        new("Kıvırcık şekillendirici krem", "Saflora", null, 41000, null, Kadikoy: 6, Nisantasi: 0),
        new("El kremi 75 ml", "Ardıç", null, 14990, null, Kadikoy: 20, Nisantasi: 10),
        new("Tırnak bakım yağı 15 ml", "Ardıç", null, 22000, null, Kadikoy: 1, Nisantasi: 0, Archived: true),
    ];

    /// <summary>Ürünlerin azalma eşiği (<c>ProductDefaultLowStockThreshold</c>).</summary>
    public const int ProductLowStockThreshold = 3;

    /// <summary>Stok girişinden bu yana gün ve notu.</summary>
    public const int ProductReceivedDaysAgo = 12;

    public const string ProductReceivedNote = "Tedarikçi teslimatı";

    /// <summary>Kadıköy sayımı (gün önce); Mor şampuan rafta 1 eksik sayılır (Sayım düzeltmesi −1).</summary>
    public const int ProductCountDaysAgo = 6;

    /// <summary>Selin Öztürk'ün tamamlanan randevusunda satılan ürün (Onarıcı şampuan ×1; OdemeAlUrun).</summary>
    public const int ProductAppointmentCustomer = 2;

    /// <summary>Randevusuz satış: El kremi ×2, nakit, Mert Demir; bugün satış saati.</summary>
    public static readonly LocalTime ProductWalkInSoldAt = new(10, 40);

    /// <summary>Kısmen iade edilen satış (Nur Ateş): Nem maskesi ×2 + Isı koruyucu ×1, kart, Defne Kaya; ertesi gün Nem maskesi ×1 iade.</summary>
    public const int ProductReturnedSaleDaysAgo = 3;

    public const int ProductReturnedCustomer = 7;

    public const string ProductReturnReason = "Saçına uymadı";

    /// <summary>Paket tanımları (Paketler.png): 10 seanslık Fön paketi satış primi %10 (KK6); bakım paketi personelin oranıyla.</summary>
    public static readonly IReadOnlyList<PackageSeed> Packages =
    [
        new("Fön paketi", "Fön", 10, 225000, 180, SaleCommissionPercent: 10m),
        new("Saç bakımı paketi", "Saç bakımı", 4, 216000, 90, SaleCommissionPercent: null),
    ];

    /// <summary>
    /// Satılmış müşteri paketleri. <see cref="CustomerPackageSeed.Redeem"/> kadar seans geçmiş randevularda paketten düşülür (o
    /// hizmetin tamamlanan randevuları bu müşteriye yazılır): Selin Öztürk'te 2 seans kalır ("Az kaldı"), Derya Şahin'in paketi 10
    /// gün içinde biter ("Süresi yaklaşan"), Melis Tunç'a dün Defne Kaya sattı (Kasa'da paket satışı, %10 satış primi).
    /// </summary>
    public static readonly IReadOnlyList<CustomerPackageSeed> CustomerPackages =
    [
        new(Customer: 2, "Saç bakımı paketi", SoldDaysAgo: 20, "Defne Kaya", "Card", Redeem: 2),
        new(Customer: 3, "Fön paketi", SoldDaysAgo: 170, "Zeynep Aksoy", "Cash", Redeem: 1),
        new(Customer: 6, "Fön paketi", SoldDaysAgo: 1, "Defne Kaya", "Card", Redeem: 0),
    ];

    /// <summary>Tamamlanan randevuların tahsilat yöntemi sırayla (Kasa: nakit, kart, havale).</summary>
    public static readonly IReadOnlyList<string> PaymentMethods = ["Cash", "Card", "Cash", "Transfer"];

    /// <summary>Kapatılmış kasa günü (KK7 örneği): Kadıköy'de bugünden önceki son nakit tahsilatlı gün, sayılan beklenenden 50 ₺ az.</summary>
    public const long CashDayDifferenceMinor = -5000;

    public const string CashDayNote = "Para üstü eksik verildi";

    /// <summary>Gün kapatma saati (şube yerel; Kadıköy 20:00'de kapanır).</summary>
    public static readonly LocalTime CashDayClosedAt = new(20, 30);

    /// <summary>
    /// Değerlendirmeler, en yeni tamamlanan randevulardan başlayarak (Degerlendirmeler.png). İlki yanıtlı, düşük puanlı olan yanıt
    /// bekliyor.
    /// </summary>
    public static readonly IReadOnlyList<ReviewSeed> Reviews =
    [
        new(5, "Defne Hanım çok ilgiliydi, saçım tam istediğim gibi oldu.", "Teşekkür ederiz, yine bekleriz."),
        new(5, "Randevu saatinde başladı, hiç beklemedim.", null),
        new(4, "Sonuç güzel, yalnız biraz kalabalıktı.", null),
        new(2, "Fön beklediğimden kısa sürdü, kısa süre sonra dağıldı.", null),
        new(5, null, null),
        new(4, "Temiz ve düzenli bir salon.", null),
    ];

    /// <summary>Paket satış saati (şube yerel).</summary>
    public static readonly LocalTime PackageSoldAt = new(15, 0);

    /// <summary>Salonun yanıtının değerlendirmeden sonra yazıldığı süre.</summary>
    public static readonly Duration ReplyDelay = Duration.FromHours(1);

    /// <summary>Değerlendirmenin randevu bitişinden sonra yazıldığı süre.</summary>
    public static readonly Duration ReviewDelay = Duration.FromHours(2);

    /// <summary>Bekleme listesi (BeklemeListesi.png): Kadıköy'de iki kişi.</summary>
    public static readonly IReadOnlyList<WaitlistSeed> Waitlist =
    [
        new(Customer: 9, "Boya", "Defne Kaya", AcceptOtherStaff: false, DatesAhead: 3, ["Afternoon"], Online: true, JoinedAgo: Duration.FromDays(1)),
        new(Customer: 11, "Saç kesimi", null, AcceptOtherStaff: true, DatesAhead: 0, ["Evening"], Online: false, JoinedAgo: Duration.FromHours(3)),
    ];

    /// <summary>Kapıda sıra (KapidaSira.png): bugün Kadıköy'de iki bilet; ilki telefonsuz, adla.</summary>
    public static readonly IReadOnlyList<WalkInSeed> WalkIns =
    [
        new("Okan Er", Customer: null, "Saç kesimi", "Mert Demir", CreatedAgo: Duration.FromMinutes(25)),
        new(null, Customer: 13, "Sakal ve kesim", "Mert Demir", CreatedAgo: Duration.FromMinutes(10)),
    ];

    /// <summary>
    /// Dilim 6 (T-131): abonelik durumu örnekleri için iki küçük marka (tek şube, sahibi tek personel, iki hizmet). Kuaför Defne
    /// Denemede kalır; Berber Kemal'in denemesi 3 gün önce bitti (Gecikti, bekleyen havale bildirimi), Nar Güzellik'inki 10 gün
    /// önce bitti ve havalesi eşleşti (Aktif). Telefonlar ayrılmış demo aralığında: +90 555 000 00 11 ve 21.
    /// </summary>
    public static readonly IReadOnlyList<BrandSeed> ExtraBrands =
    [
        new("Berber Kemal", "barber", "Kemal Aslan", "+905550000011", "Berber",
            new DemoBranch("Merkez", "Osmanağa Mah. Söğütlü Çeşme Cad. No: 40", "Kadıköy", "İstanbul", Week(IsoDayOfWeek.Monday, IsoDayOfWeek.Saturday, 9, 20)),
            [new("Saç kesimi", 30, 35000), new("Sakal", 20, 20000)], "PastDue", DaysSinceTrialEnd: 3),
        new("Nar Güzellik", "beauty", "Nazlı Erdem", "+905550000021", "Güzellik uzmanı",
            new DemoBranch("Merkez", "Kültür Mah. Plevne Bulv. No: 15", "Konak", "İzmir", Week(IsoDayOfWeek.Tuesday, IsoDayOfWeek.Sunday, 10, 19)),
            [new("Cilt bakımı", 60, 90000), new("Kaş tasarımı", 30, 30000)], "Active", DaysSinceTrialEnd: 10),
    ];

    /// <summary>Küçük markaların hizmet kategorisi.</summary>
    public const string ExtraBrandCategory = "Hizmetler";

    /// <summary>
    /// Platform paneli demo kullanıcıları (K2 rolleri; KK4: Destek'te kilitli butonlar). Telefonlar +90 555 000 99 0x.
    /// </summary>
    public static readonly IReadOnlyList<PlatformUserSeed> PlatformUsers =
    [
        new("Deniz Yılmaz", "PlatformAdmin", "+905550009901"),
        new("Burak Şen", "PlatformSupport", "+905550009902"),
        new("İpek Doğan", "PlatformFinance", "+905550009903"),
    ];

    /// <summary>Nişantaşı'na sonradan eklenen, randevusu olmayan personel (Ayarlar → Roller: şube ve rol çeşitliliği).</summary>
    public static readonly StaffSeed LateStaff =
        new("Seda Aydın", "Kuaför", "Staff", "+905550000005", "#5B7F5B", IsBookableOnline: false, Branch.Nisantasi, Week(IsoDayOfWeek.Tuesday, IsoDayOfWeek.Saturday, 10, 19));

    /// <summary>Bekleyen SMS gönderen adı başvurusu (Kuaför Defne; 3–11 büyük harf).</summary>
    public const string SmsSenderName = "KUAFORDEFNE";

    /// <summary>Sahte Google Takvim bağlantısının hesabı (Defne Kaya; uydurma adres).</summary>
    public const string CalendarAccount = "defne.kaya@ornek.com";

    /// <summary>Aynı hesabın maskeli hâli.</summary>
    public const string CalendarAccountMasked = "de***@ornek.com";

    /// <summary>
    /// Plan fiyatı tanımlı değilken (S-14) demo banka hareketinin tutarı (kuruş). Fiyat değildir: beklenen tutar yokken hareket
    /// "Kontrol edin" görünür; fiyat tanımlıysa kodu taşıyan hareket fatura tutarıyla yazılır ("Kod tutuyor").
    /// </summary>
    public const long BankTransferFallbackMinor = 100000;

    /// <summary>Kodu taşımayan aday hareketin tutar farkı (kuruş).</summary>
    public const long BankTransferMismatchMinor = -5000;

    /// <summary>Bekleyen havale bildirimlerinin yaşı.</summary>
    public static readonly Duration SubscriptionNoticeAge = Duration.FromHours(20);
    public static readonly Duration CreditNoticeAge = Duration.FromHours(3);
    public static readonly Duration SmsSenderAge = Duration.FromDays(2);

    /// <summary>
    /// Tekrar zamanı listesi (dilim 7, MusterilerTekrar): düzenli gelip son ziyareti olağan aralığının 1,5 katını aşmış müşteriler.
    /// Ziyaretler son ziyaretten geriye aralık adımlarıyla yazılır (pazar bir gün öne alınır); bu müşterilerin yaklaşan randevusu
    /// yoktur ve olağan randevu döngüsüne girmezler. Telefonları <see cref="Customers"/>'tan sonra gelir.
    /// </summary>
    public static readonly IReadOnlyList<RebookSeed> RebookCustomers =
    [
        new("Burcu Aydın", "Boya", "Can Yücel", IntervalDays: 42, Visits: 7, LastVisitDaysAgo: 84),
        new("Seda Yıldız", "Saç kesimi", "Mert Demir", IntervalDays: 28, Visits: 9, LastVisitDaysAgo: 49),
        new("Oya Tekin", "Boya", "Defne Kaya", IntervalDays: 56, Visits: 5, LastVisitDaysAgo: 98),
        new("Merve Doğan", "Fön", "Defne Kaya", IntervalDays: 28, Visits: 11, LastVisitDaysAgo: 50),
        new("Gamze Çelik", "Manikür", "Zeynep Aksoy", IntervalDays: 21, Visits: 12, LastVisitDaysAgo: 36),
        new("İpek Şen", "Kaş ve kirpik", "Zeynep Aksoy", IntervalDays: 28, Visits: 6, LastVisitDaysAgo: 44),
    ];

    /// <summary>Demo müşterisinin telefonu: +90 555 001 00xx (sıra 1'den).</summary>
    public static PhoneNumber CustomerPhone(int index) => PhoneNumber.Parse($"+9055500100{index + 1:00}");

    /// <summary>Demo markalarının sahip telefonları (ilk sıra Kuaför Defne); seed markaları bunlarla tanır.</summary>
    public static IEnumerable<PhoneNumber> OwnerPhones() => [OwnerPhone, .. ExtraBrands.Select(b => PhoneNumber.Parse(b.OwnerPhone))];

    private static List<DemoHours> Week(IsoDayOfWeek from, IsoDayOfWeek to, int startHour, int endHour) =>
        [.. Enumerable.Range((int)from, to - from + 1).Select(d => new DemoHours((IsoDayOfWeek)d, new LocalTime(startHour, 0), new LocalTime(endHour, 0)))];

    internal enum Branch
    {
        Kadikoy,
        Nisantasi,
    }

    internal sealed record StaffSeed(
        string FullName, string Title, string Role, string Phone, string CalendarColor, bool IsBookableOnline, Branch Branch, IReadOnlyList<DemoHours> Hours);

    internal sealed record BrandSeed(
        string BusinessName, string IndustryCode, string OwnerName, string OwnerPhone, string OwnerTitle, DemoBranch Branch,
        IReadOnlyList<SimpleServiceSeed> Services, string Subscription, int DaysSinceTrialEnd);

    internal sealed record SimpleServiceSeed(string Name, int DurationMinutes, long PriceMinor);

    internal sealed record PlatformUserSeed(string FullName, string Role, string Phone);

    internal sealed record PackageSeed(string Name, string Service, int SessionCount, long PriceMinor, int ValidityDays, decimal? SaleCommissionPercent);

    internal sealed record CustomerPackageSeed(int Customer, string Package, int SoldDaysAgo, string Seller, string Method, int Redeem);

    internal sealed record ProductSeed(
        string Name, string? Manufacturer, string? Barcode, long PriceMinor, decimal? SaleCommissionPercent, int Kadikoy, int Nisantasi, bool Archived = false);

    internal sealed record GiftVoucherSeed(int? Customer, long AmountMinor, int ValidityDays, int DaysAgo, string Method);

    internal sealed record ReviewSeed(int Rating, string? Comment, string? Reply);

    internal sealed record WaitlistSeed(
        int Customer, string Service, string? Staff, bool AcceptOtherStaff, int DatesAhead, IReadOnlyList<string> TimeWindows, bool Online, Duration JoinedAgo);

    internal sealed record RebookSeed(string Name, string Service, string Staff, int IntervalDays, int Visits, int LastVisitDaysAgo);

    internal sealed record WalkInSeed(string? Name, int? Customer, string Service, string? Staff, Duration CreatedAgo);

    internal sealed record ServiceSeed(
        string Category, string Name, string? Description, int DurationMinutes, long PriceMinor, bool StartingFrom, bool? RequiresApproval, IReadOnlyList<string> Staff,
        decimal? DepositPercent = null, long? DepositAmountMinor = null)
    {
        public bool HasDeposit => DepositPercent is not null || DepositAmountMinor is not null;
    }
}

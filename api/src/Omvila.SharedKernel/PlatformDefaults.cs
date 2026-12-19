using NodaTime;

namespace Omvila.SharedKernel;

/// <summary>
/// Platform düzeyindeki adlandırılmış varsayılanlar. Her biri docs/alan/sureler-ve-ayarlar.md'deki satıra
/// karşılık gelir; değer değişirse önce o tablo, sonra bu sınıf değişir (AGENTS.md § 5: sabit değer yok).
/// Ortama göre değişen teknik ayarlar (süreler, anahtarlar) appsettings'tedir.
/// </summary>
public static class PlatformDefaults
{
    /// <summary>guvenlik-kvkk.md § Dosya yükleme: dekont en fazla 5 MB (PDF, JPG, PNG).</summary>
    public const long PaymentReceiptMaxBytes = 5L * 1024 * 1024;

    /// <summary>
    /// guvenlik-kvkk.md § Dosya yükleme: çok parçalı yükleme ucunun gövde sınırı = dosya sınırı + bu pay (64 KB). Pay sınır
    /// çizgileri, parça başlıkları ve küçük metin alanları (dryRun, purpose, senderName…) içindir; gövde form okunmadan kesilir.
    /// </summary>
    public const long MultipartOverheadBytes = 64L * 1024;

    /// <summary>guvenlik-kvkk.md § Dosya yükleme: logo en fazla 2 MB (PNG, JPG; T-159).</summary>
    public const long BrandLogoMaxBytes = 2L * 1024 * 1024;

    /// <summary>alan-modeli.md § Brand.LogoUrl "En az 400×400": logonun iki kenarı da en az 400 piksel (T-159).</summary>
    public const int BrandLogoMinSidePixels = 400;

    /// <summary>T-159 (2): sunucu logonun uzun kenarını en fazla 1024 piksele küçültür.</summary>
    public const int BrandLogoMaxSidePixels = 1024;

    /// <summary>T-160 (2): personel fotoğrafı logoyla aynı sınırda, en fazla 2 MB (PNG, JPG).</summary>
    public const long StaffPhotoMaxBytes = 2L * 1024 * 1024;

    /// <summary>T-160 (2): personel fotoğrafının iki kenarı da en az 400 piksel.</summary>
    public const int StaffPhotoMinSidePixels = 400;

    /// <summary>T-160 (2): sunucu fotoğrafın uzun kenarını en fazla 1024 piksele küçültür.</summary>
    public const int StaffPhotoMaxSidePixels = 1024;

    /// <summary>sureler-ve-ayarlar.md GalleryMaxPhotos: salon galerisinde en fazla 10 fotoğraf (T-165 (2)).</summary>
    public const int GalleryMaxPhotos = 10;

    /// <summary>T-165 (3): galeri fotoğrafı logoyla aynı sınırda, en fazla 2 MB (PNG, JPG).</summary>
    public const long GalleryPhotoMaxBytes = 2L * 1024 * 1024;

    /// <summary>T-165 (3): galeri fotoğrafının iki kenarı da en az 400 piksel.</summary>
    public const int GalleryPhotoMinSidePixels = 400;

    /// <summary>T-165 (3): sunucu galeri fotoğrafının uzun kenarını en fazla 1024 piksele küçültür.</summary>
    public const int GalleryPhotoMaxSidePixels = 1024;

    /// <summary>sureler-ve-ayarlar.md § Abonelik ve platform: SlugRedirectDays.</summary>
    public const int SlugRedirectDays = 30;

    /// <summary>Şube saat dilimi varsayılanı (AGENTS.md § 5, ADR-0003, dilim-01 § Alan kuralları).</summary>
    public const string DefaultTimeZoneId = "Europe/Istanbul";

    /// <summary>sureler-ve-ayarlar.md § Tekrar randevu: olağan aralık için en az 3 tamamlanan ziyaret (farklı gün).</summary>
    public const int RebookMinVisits = 3;

    /// <summary>sureler-ve-ayarlar.md § Tekrar randevu: aralık son 5 ziyaretin gün farklarından hesaplanır.</summary>
    public const int RebookIntervalSampleSize = 5;

    /// <summary>sureler-ve-ayarlar.md § Tekrar randevu: son ziyaretten geçen gün olağan aralığın 1,5 katını aşınca tekrar zamanı gelir.</summary>
    public const decimal RebookOverdueFactor = 1.5m;

    /// <summary>sureler-ve-ayarlar.md § Tekrar randevu: "Arandı" işaretli müşteri 14 gün listede görünmez.</summary>
    public const int RebookCalledSnoozeDays = 14;

    /// <summary>Kayıtta oluşan ilk şubenin adı (dilim-01 § Alan kuralları: ad "Merkez").</summary>
    public const string FirstBranchName = "Merkez";

    /// <summary>Para birimi varsayılanı (alan-modeli.md § Brand.DefaultCurrencyCode).</summary>
    public const Currency DefaultCurrency = Currency.TRY;

    /// <summary>sureler-ve-ayarlar.md § Randevu kuralları: CheckInEarliestMinutes ("Geldi" en erken başlangıçtan 60 dk önce; A10).</summary>
    public const int CheckInEarliestMinutes = 60;

    /// <summary>sureler-ve-ayarlar.md § Randevu kuralları: RecurringHorizonMonths (tekrarlayan randevuda somut üretilen ufuk).</summary>
    public const int RecurringHorizonMonths = 3;

    /// <summary>
    /// sureler-ve-ayarlar.md § Randevu kuralları: OvernightLatestEnd 06:00 (gece yarısını aşan çalışma aralığı ertesi gün en geç bu
    /// saatte biter; yol-haritasi.md B7, T-163).
    /// </summary>
    public static readonly LocalTime OvernightLatestEnd = new(6, 0);

    /// <summary>sureler-ve-ayarlar.md § Kimlik ve güvenlik: AccessCodeValidityAfterEndDays (SMS bağlantısı randevu bitişinden 7 gün sonra geçersiz).</summary>
    public const int AccessCodeValidityAfterEndDays = 7;

    /// <summary>musaitlik.md § Çok kalemli randevu: v1'de aynı randevuda en fazla 5 kalem (sözleşme items maxItems 5).</summary>
    public const int MaxItemsPerAppointment = 5;

    /// <summary>musaitlik.md § Katman 2: randevu yazma kilidinin zaman aşımı (lock_timeout = 5s); aşılırsa 503 try_again.</summary>
    public const int AppointmentLockTimeoutSeconds = 5;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: QuietHoursLocal başlangıcı (22:00, şube yerel).</summary>
    public const int QuietHoursStartHour = 22;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: QuietHoursLocal bitişi (08:00; müşteri hatırlatması bu saate kayar).</summary>
    public const int QuietHoursEndHour = 8;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: DailySummaryLocalTime (20:00, şube yerel; "Her akşam 20:00").</summary>
    public const int DailySummaryHour = 20;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: WeeklySummaryLocalTime (pazartesi 09:00, markanın ana şubesinin saat dilimi; T-146).</summary>
    public const int WeeklySummaryHour = 9;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: UnansweredRequestDigestLocalTime (her gün 09:00, markanın saat dilimi; T-147).</summary>
    public const int UnansweredRequestDigestHour = 9;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: PushTitleMaxChars (40).</summary>
    public const int PushTitleMaxChars = 40;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: PushBodyMaxChars (90).</summary>
    public const int PushBodyMaxChars = 90;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: LowCreditThreshold 200 (bakiye bunun altına inince "Kontör azaldı").</summary>
    public const int LowCreditThreshold = 200;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: SmsUsageWindowDays 30 ("bu tempoyla ~18 gün yeter" son 30 günün ortalamasıyla; sözleşme SmsOverview).</summary>
    public const int SmsUsageWindowDays = 30;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: WhatsAppStatusWindowHours 24 (teslim durumu bu süre boyunca sorgulanır; T-176).</summary>
    public const int WhatsAppStatusWindowHours = 24;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: OtpSmsAfterUndeliveredWhatsAppHours 24 (bu süre içinde WhatsApp'tan teslim edilemeyen kodun sahibine sonraki kod SMS açıkken doğrudan SMS'ten gider; T-176 (10), T-177).</summary>
    public const int OtpSmsAfterUndeliveredWhatsAppHours = 24;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: SmsStatusWindowHours 48 (sorguyla raporlanan SMS'in teslim durumu bu süre boyunca sorgulanır; Mutlucell kapalı telefonu 24 saat dener; T-03).</summary>
    public const int SmsStatusWindowHours = 48;

    /// <summary>sureler-ve-ayarlar.md § Bildirim ve iletişim: ReviewInviteDelayMinutes (değerlendirme daveti tamamlandıktan 120 dk sonra).</summary>
    public const int ReviewInviteDelayMinutes = 120;

    /// <summary>sureler-ve-ayarlar.md § Abonelik ve platform: ReviewPublicThreshold (puan ve "En çok övülen" için en az 5 değerlendirme).</summary>
    public const int ReviewPublicThreshold = 5;

    /// <summary>sureler-ve-ayarlar.md § Abonelik ve platform: ReviewOverviewWindowDays ("Ortalama · son 90 gün", "En çok övülen").</summary>
    public const int ReviewOverviewWindowDays = 90;

    /// <summary>sureler-ve-ayarlar.md § Kapora: TransferCodePrefix varsayılanı ("OMV-7K2X").</summary>
    public const string TransferCodePrefix = "OMV";

    /// <summary>sureler-ve-ayarlar.md § Kapora: TransferWindowMinutes varsayılanı (havale süresi 120 dk).</summary>
    public const int TransferWindowMinutes = 120;

    /// <summary>sureler-ve-ayarlar.md § Bekleme listesi ve kapıda sıra: WaitlistOfferHoldMinutes (boşalan saat 15 dk tutulur).</summary>
    public const int WaitlistOfferHoldMinutes = 15;

    /// <summary>sureler-ve-ayarlar.md § Bekleme listesi ve kapıda sıra: WaitlistMorningEndHour ("Sabah" 12:00'den önce başlayan saat; T-90).</summary>
    public const int WaitlistMorningEndHour = 12;

    /// <summary>sureler-ve-ayarlar.md § Bekleme listesi ve kapıda sıra: WaitlistAfternoonEndHour ("Öğleden sonra" 12:00–17:00, "Akşam" 17:00 ve sonrası; T-90).</summary>
    public const int WaitlistAfternoonEndHour = 17;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: DeletionRequestDueDays 30 (silme talepleri 30 gün içinde tamamlanır).</summary>
    public const int DeletionRequestDueDays = 30;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: TransactionRetentionYears izinli değerleri (3, 5, 10; varsayılan ilki).</summary>
    public static readonly IReadOnlyList<int> TransactionRetentionYearsAllowed = [3, 5, 10];

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: DataExportLinkValidityDays 7 (dışa aktarma indirme bağlantısı).</summary>
    public const int DataExportLinkValidityDays = 7;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: AuditLogRetentionYears 2 (denetim kaydının kişisel ayrıntıları; T-121).</summary>
    public const int AuditLogRetentionYears = 2;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: OutboxRetentionDays 180 (gönderilmiş bildirimin alıcı telefonu, değerleri ve metni silinir, sayaçlar kalır; T-169).</summary>
    public const int OutboxRetentionDays = 180;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: NotificationInboxRetentionDays 180 (panel ve müşteri uygulaması bildirim listeleri; T-169).</summary>
    public const int NotificationInboxRetentionDays = 180;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: ExpiredCredentialRetentionDays 30 (OTP, yenileme jetonu, güvenilen cihaz süre dolumundan sonra; T-169).</summary>
    public const int ExpiredCredentialRetentionDays = 30;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: InactiveDeviceRetentionDays 30 (pasif push cihazı son görülmeden sonra; T-169).</summary>
    public const int InactiveDeviceRetentionDays = 30;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: LaunchNotificationRetentionYears 3 (açılış duyurusu onay kaydı; T-154 (3), T-169).</summary>
    public const int LaunchNotificationRetentionYears = 3;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: ProcessedEventRetentionDays 30 (işlenmiş entegrasyon olayı yükleri; T-169).</summary>
    public const int ProcessedEventRetentionDays = 30;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: DevSmsLogRetentionDays 30 (sahte SMS günlüğü, yalnız test ortamları; T-169).</summary>
    public const int DevSmsLogRetentionDays = 30;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: JobRunRetentionDays 7 (periyodik iş çalışma kayıtları, infra.job_runs; saniyede bir çalışan işler günde ~160 bin satır yazar).</summary>
    public const int JobRunRetentionDays = 7;

    /// <summary>sureler-ve-ayarlar.md § KVKK ve saklama: WalkInTicketRetentionDays 30 (karta bağlı olmayan kapıda sıra bileti sıra gününden sonra silinir; T-169).</summary>
    public const int WalkInTicketRetentionDays = 30;

    /// <summary>sureler-ve-ayarlar.md § Paketler: PackageExpiringSoonDays 30 ("Süresi yaklaşan": 30 gün içinde biten Active paketler).</summary>
    public const int PackageExpiringSoonDays = 30;

    /// <summary>sureler-ve-ayarlar.md § Paketler: PackageLowSessionThreshold 2 (Paketlerim "Az kaldı": kalan seans bu sayıyı geçmiyorsa; T-101).</summary>
    public const int PackageLowSessionThreshold = 2;

    /// <summary>sureler-ve-ayarlar.md § Sadakat kartı: LoyaltyStampTargetMin 2 (hedefin alt sınırı; C6).</summary>
    public const int LoyaltyStampTargetMin = 2;

    /// <summary>sureler-ve-ayarlar.md § Sadakat kartı: LoyaltyStampTargetMax 50 (hedefin üst sınırı; C6).</summary>
    public const int LoyaltyStampTargetMax = 50;

    /// <summary>sureler-ve-ayarlar.md § Sadakat kartı: StampTarget varsayılanı 10 (kural kaydedilmeden formun açılış değeri; C6).</summary>
    public const int LoyaltyDefaultStampTarget = 10;

    /// <summary>sureler-ve-ayarlar.md § Sadakat kartı: hediyenin geçerliliği seçenekleri (gün); null = süresiz (C6).</summary>
    public static readonly IReadOnlyList<int> LoyaltyRewardValidityDayOptions = [90, 180, 365];

    /// <summary>sureler-ve-ayarlar.md § Hediye çeki: GiftVoucherMinAmountMinor 50 ₺ (satış tutarının alt sınırı; C4).</summary>
    public const long GiftVoucherMinAmountMinor = 5_000;

    /// <summary>sureler-ve-ayarlar.md § Hediye çeki: GiftVoucherMaxAmountMinor 50.000 ₺ (satış tutarının üst sınırı; C4).</summary>
    public const long GiftVoucherMaxAmountMinor = 5_000_000;

    /// <summary>sureler-ve-ayarlar.md § Hediye çeki: GiftVoucherValidityOptionsDays (satışta seçilen geçerlilik, gün; C4, H-06).</summary>
    public static readonly IReadOnlyList<int> GiftVoucherValidityOptionsDays = [180, 365, 730];

    /// <summary>sureler-ve-ayarlar.md § Hediye çeki: GiftVoucherDefaultValidityDays 365 (satış penceresinde önce seçili; C4).</summary>
    public const int GiftVoucherDefaultValidityDays = 365;

    /// <summary>sureler-ve-ayarlar.md § Hediye çeki: GiftVoucherExpiringSoonDays 30 ("Süresi yaklaşan" bloğu; C4).</summary>
    public const int GiftVoucherExpiringSoonDays = 30;

    /// <summary>sureler-ve-ayarlar.md § Hediye çeki: MaxGiftVoucherRedemptions 2 (bir randevuda en çok çek; C4).</summary>
    public const int MaxGiftVoucherRedemptions = 2;

    /// <summary>sureler-ve-ayarlar.md § Ürün satışı ve stok: ProductDefaultLowStockThreshold 3 (ürün eklerken azalma eşiği; C3).</summary>
    public const int ProductDefaultLowStockThreshold = 3;

    /// <summary>sureler-ve-ayarlar.md § Ürün satışı ve stok: ProductMaxLineQuantity 99 (bir satış satırında en çok adet; C3).</summary>
    public const int ProductMaxLineQuantity = 99;

    /// <summary>sureler-ve-ayarlar.md § Ürün satışı ve stok: ProductMaxMovementQuantity 9.999 (bir stok hareketinde en çok adet; C3).</summary>
    public const int ProductMaxMovementQuantity = 9_999;
}

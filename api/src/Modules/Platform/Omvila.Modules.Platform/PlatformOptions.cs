namespace Omvila.Modules.Platform;

/// <summary>
/// "Platform" bölümü (sureler-ve-ayarlar.md § Abonelik ve platform). Deneme kontörü, plan değerleri, KDV oranı ve OMVILA hesap
/// bilgisi S-14 gereği yapılandırmadan/veriden okunur; kodda yazılmaz. Boşsa ilgili alan istemciye null döner.
/// </summary>
public sealed class PlatformOptions
{
    public const string Section = "Platform";

    /// <summary>TrialDays.</summary>
    public int TrialDays { get; set; }

    /// <summary>PastDueGraceDays: gecikmeden kaç gün sonra salt okunur.</summary>
    public int PastDueGraceDays { get; set; }

    /// <summary>ReadOnlyToCancelledDays: salt okunurdan kaç gün sonra iptal (durum-makinesi.md § 8 "30 gün"; T-118).</summary>
    public int ReadOnlyToCancelledDays { get; set; }

    /// <summary>CancelledArchiveDays: iptalden kaç gün sonra marka arşive alınır.</summary>
    public int CancelledArchiveDays { get; set; }

    /// <summary>
    /// ArchivedBrandDeletionDays: arşivden kaç gün sonra markanın müşteri ve personel verisi anonimleşir (veri işleme eki: en geç 90;
    /// kisisel-veri-envanteri.md § 7 E5).
    /// </summary>
    public int ArchivedBrandDeletionDays { get; set; }

    /// <summary>TrialEndingNoticeDays: owner.trial_ending e-postası deneme bitmeden kaç gün önce (bildirimler.md: 3).</summary>
    public int TrialEndingNoticeDays { get; set; }

    /// <summary>ReadOnlyNoticeDays: salt okunura geçmeden kaç gün önce son hatırlatma e-postası (brif C3; T-143).</summary>
    public int ReadOnlyNoticeDays { get; set; }

    /// <summary>ArchiveNoticeDays: arşivden kaç gün önce uyarı e-postası (brif C5; T-143).</summary>
    public int ArchiveNoticeDays { get; set; }

    /// <summary>PaymentNoticeMatchBusinessDays: havale bildirimi en geç kaç iş günü içinde eşleştirilir (e-postalarda söylenir).</summary>
    public int PaymentNoticeMatchBusinessDays { get; set; }

    /// <summary>AdvanceSubscriptionStatuses turu (dakika). Kurallar gün bazlıdır; saatlik tur yeterlidir.</summary>
    public int AdvanceSubscriptionStatusesIntervalMinutes { get; set; }

    /// <summary>StalledOnboardingDays: kaydının üzerinden bu kadar gün geçip kurulumu eksik marka ekip e-postasında listelenir (T-180).</summary>
    public int StalledOnboardingDays { get; set; }

    /// <summary>StalledOnboardingDigestHour: kurulumda takılanlar e-postasının kuyruğa girdiği saat (Europe/Istanbul, 0–23; T-180).</summary>
    public int StalledOnboardingDigestHour { get; set; }

    /// <summary>QueueStalledOnboardingDigest turu (dakika); saatlik tur yeterlidir, tekrarı e-posta damgası önler.</summary>
    public int QueueStalledOnboardingDigestIntervalMinutes { get; set; }

    /// <summary>Banka dökümü CSV'sinin en büyük boyutu (bayt; adminImportBankTransactions errors.file = [too_large]; T-124).</summary>
    public int BankImportMaxBytes { get; set; }

    /// <summary>Banka dökümü CSV'sinde en çok satır (başlık hariç).</summary>
    public int BankImportMaxRows { get; set; }

    /// <summary>LaunchNotificationMaxPerIpPerHour: "Haber al" formunda IP başına saatlik kayıt sınırı (T-153).</summary>
    public int LaunchNotificationMaxPerIpPerHour { get; set; }

    /// <summary>Deneme aboneliğinin bağlandığı plan (Trialing'de her şey açıktır; durum-makinesi.md).</summary>
    public string TrialPlanCode { get; set; } = string.Empty;

    /// <summary>TrialCredits ([DENEME KONTÖRÜ]). Boşsa hediye yazılmaz.</summary>
    public int? TrialCredits { get; set; }

    /// <summary>TrialCampaignMaxDays: deneme kampanyasında en uzun süre (T-188).</summary>
    public int TrialCampaignMaxDays { get; set; }

    /// <summary>TrialCampaignMaxCredits: deneme kampanyasında en çok hediye SMS (T-188).</summary>
    public int TrialCampaignMaxCredits { get; set; }

    /// <summary>TrialOfferCacheSeconds: publicGetTrialOffer önbellek süresi (T-188).</summary>
    public int TrialOfferCacheSeconds { get; set; }

    /// <summary>Fatura KDV oranı (yüzde; S-14). Boşsa vergi 0 yazılır (T-118).</summary>
    public decimal? VatRatePercent { get; set; }

    /// <summary>OmvilaBankAccount ([OMVILA ŞİRKET UNVANI], [OMVILA IBAN]). Boşsa havale bilgisi null döner.</summary>
    public OmvilaBankAccountOptions OmvilaBankAccount { get; set; } = new();

    /// <summary>Mobil sürüm kuralının varsayılanları, cihaz penceresi ve önbellek süresi (T-183).</summary>
    public AppVersionOptions AppVersions { get; set; } = new();

    /// <summary>Dikkat işaretlerinin eşikleri (Dilim 12, T-185).</summary>
    public BrandAttentionOptions BrandAttention { get; set; } = new();

    /// <summary>Yalnız geliştirme ve test: migrate sonrası eklenecek planlar (S-14: fiyatsız, sınırsız).</summary>
    public IList<PlanSeed> SeedPlans { get; } = [];

    /// <summary>Yalnız geliştirme ve test: migrate sonrası eklenecek kontör paketleri (fiyatsız).</summary>
    public IList<CreditPackageSeed> SeedCreditPackages { get; } = [];

    internal bool IsValid() =>
        TrialDays > 0 && PastDueGraceDays > 0 && ReadOnlyToCancelledDays > 0 && CancelledArchiveDays > 0 && ArchivedBrandDeletionDays > 0
        && TrialEndingNoticeDays > 0 && TrialEndingNoticeDays < TrialDays && AdvanceSubscriptionStatusesIntervalMinutes > 0
        && ReadOnlyNoticeDays > 0 && ReadOnlyNoticeDays < PastDueGraceDays && ArchiveNoticeDays > 0 && ArchiveNoticeDays < CancelledArchiveDays
        && PaymentNoticeMatchBusinessDays > 0
        && StalledOnboardingDays > 0 && StalledOnboardingDigestHour is >= 0 and <= 23 && QueueStalledOnboardingDigestIntervalMinutes > 0
        && BankImportMaxBytes > 0 && BankImportMaxRows > 0 && LaunchNotificationMaxPerIpPerHour > 0
        && !string.IsNullOrWhiteSpace(TrialPlanCode) && TrialCredits is null or > 0
        && TrialCampaignMaxDays >= TrialDays && TrialCampaignMaxCredits >= (TrialCredits ?? 0) && TrialOfferCacheSeconds > 0
        && VatRatePercent is null or (>= 0 and <= 100)
        && OmvilaBankAccount.IsEmptyOrValid()
        && AppVersions.IsValid()
        && BrandAttention.IsValid()
        && SeedPlans.All(p => !string.IsNullOrWhiteSpace(p.Code) && !string.IsNullOrWhiteSpace(p.Name))
        && SeedCreditPackages.All(p => !string.IsNullOrWhiteSpace(p.Code) && !string.IsNullOrWhiteSpace(p.Name) && p.Credits > 0);
}

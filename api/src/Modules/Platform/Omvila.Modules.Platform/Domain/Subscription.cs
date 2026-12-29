using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Domain;

/// <summary>
/// Markanın aboneliği (alan-modeli.md § Subscription; marka başına bir). Durumlar durum-makinesi.md § 8; her geçiş bir metottur.
/// Dönem günleri OMVILA'nın faturalama takvimindedir (<see cref="BillingCalendar"/>). Kartla ödeme (T-06) yazılmadı: ödeme yolu
/// şimdilik yalnız havale.
/// </summary>
internal sealed class Subscription
{
    public const int TransferCodeMaxLength = 20;

    private Subscription()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid PlanId { get; private set; }

    public BillingCycle BillingCycle { get; private set; }

    public SubscriptionStatus Status { get; private set; }

    public LocalDate? TrialEndsOn { get; private set; }

    public LocalDate CurrentPeriodStart { get; private set; }

    public LocalDate CurrentPeriodEnd { get; private set; }

    public LocalDate? PastDueSince { get; private set; }

    public LocalDate? ReadOnlySince { get; private set; }

    public bool CancelAtPeriodEnd { get; private set; }

    public Instant? CancelledUtc { get; private set; }

    public LocalDate? CancelledOn { get; private set; }

    /// <summary>Son kullanılan ödeme yolu; henüz ödeme yoksa boş.</summary>
    public SubscriptionPaymentMethod? PaymentMethod { get; private set; }

    /// <summary>Sabit abonelik havale kodu (ABN-KD-1125); her dönem aynı.</summary>
    public string TransferCode { get; private set; } = string.Empty;

    /// <summary>Sabit kontör havale kodu (KNT-KD-1125; T-116).</summary>
    public string CreditTransferCode { get; private set; } = string.Empty;

    /// <summary>Kayıtta uygulanan deneme kampanyası (T-188); standart denemede boş.</summary>
    public Guid? TrialCampaignId { get; private set; }

    public int BranchCount { get; private set; }

    public int StaffCount { get; private set; }

    /// <summary>owner.trial_ending e-postası yazıldı (bir kez).</summary>
    public Instant? TrialEndingNotifiedUtc { get; private set; }

    /// <summary>İptalden CancelledArchiveDays sonra marka arşive alındı (iş bir kez yapar).</summary>
    public Instant? BrandArchivedUtc { get; private set; }

    /// <summary>
    /// Arşivden ArchivedBrandDeletionDays sonra markanın müşteri ve personel verisi anonimleştirildi (kisisel-veri-envanteri.md
    /// § 7 E5; PurgeArchivedBrandData bir kez yapar).
    /// </summary>
    public Instant? BrandDataErasedUtc { get; private set; }

    /// <summary>Salt okunurdan önceki son hatırlatma yazıldı (gecikme dönemi başına bir kez; ödeme gelince sıfırlanır).</summary>
    public Instant? ReadOnlySoonNotifiedUtc { get; private set; }

    /// <summary>Arşivden önceki uyarı yazıldı (bir kez).</summary>
    public Instant? ArchiveSoonNotifiedUtc { get; private set; }

    /// <summary>Marka askıya alınınca sürenin durduğu gün (K3, T-189); süre işliyorsa boş.</summary>
    public LocalDate? PausedOn { get; private set; }

    /// <summary>
    /// Planın seçildiği an (salon, platform ekibi veya eşleşen ilk ödeme; T-192). Boşsa plan yalnız deneme planıdır: fatura kesilmez.
    /// </summary>
    public Instant? PlanSelectedUtc { get; private set; }

    public Instant CreatedUtc { get; private set; }

    /// <summary>Satır sürümü (xmin; If-Match).</summary>
    public uint Version { get; private set; }

    /// <summary>Salon planını kendisi seçebilir mi: ilk abonelik ödemesine kadar (T-192).</summary>
    public bool CanSelectPlan =>
        PaymentMethod is null && Status is (SubscriptionStatus.Trialing or SubscriptionStatus.PastDue or SubscriptionStatus.ReadOnly);

    /// <summary>Kalan ve geçen günlerin sayılacağı gün: süre durduysa durduğu gün, işliyorsa bugün (K3).</summary>
    public LocalDate CountingDay(LocalDate today) => PausedOn is { } paused && paused < today ? paused : today;

    // Kural: durum-makinesi.md § 8 "Askıda süre durur" (K3, T-189)
    public void Pause(LocalDate today) => PausedOn ??= today;

    /// <summary>
    /// Marka yeniden açıldı: deneme bitişi, dönem sonu, gecikme, salt okunur ve iptal günleri askıda geçen gün kadar kayar. Dönem başı
    /// yalnız denemede kayar: ücretli dönemin faturası dönem başıyla eşleşir (SubscriptionBilling), kayarsa ikinci fatura kesilir.
    /// </summary>
    // Kural: durum-makinesi.md § 8 "Askıda süre durur" (K3, T-189)
    public void Resume(LocalDate today)
    {
        if (PausedOn is not { } paused)
        {
            return;
        }

        PausedOn = null;
        var days = Math.Max(0, Period.DaysBetween(paused, today));
        if (Status == SubscriptionStatus.Trialing)
        {
            CurrentPeriodStart = CurrentPeriodStart.PlusDays(days);
        }

        CurrentPeriodEnd = CurrentPeriodEnd.PlusDays(days);
        TrialEndsOn = TrialEndsOn?.PlusDays(days);
        PastDueSince = PastDueSince?.PlusDays(days);
        ReadOnlySince = ReadOnlySince?.PlusDays(days);
        CancelledOn = CancelledOn?.PlusDays(days);
    }

    /// <summary>
    /// Plan değişikliği (sözleşme adminChangePlan): hemen geçerlidir, yeni fiyat bir sonraki faturadan uygulanır. Sınır denetimi
    /// (personel, şube) çağıranda yapılır; etkin olmayan plan verilmez. Ödenmeyen dönem henüz faturalanmadıysa
    /// (<paramref name="periodInvoiced"/> false) dönem sonu yeni fatura dönemine göre yeniden hesaplanır.
    /// </summary>
    public void ChangePlan(Guid planId, BillingCycle billingCycle, bool periodInvoiced, Instant now)
    {
        PlanId = planId;
        BillingCycle = billingCycle;
        PlanSelectedUtc ??= now;
        if (!periodInvoiced && Status is (SubscriptionStatus.PastDue or SubscriptionStatus.ReadOnly))
        {
            CurrentPeriodEnd = BillingCalendar.PeriodEnd(CurrentPeriodStart, billingCycle);
        }
    }

    /// <summary>Salonun plan seçimi (sözleşme manageSelectPlan): ilk ödemeye kadar; durum ve gecikme süresi değişmez.</summary>
    // Kural: T-192 (durum-makinesi.md § 8)
    public Result SelectPlan(Guid planId, BillingCycle billingCycle, bool periodInvoiced, Instant now)
    {
        if (!CanSelectPlan)
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        ChangePlan(planId, billingCycle, periodInvoiced, now);
        return Result.Success();
    }

    /// <summary>
    /// Deneme: bugün başlar, TrialEndsOn = bugün + trialDays; o gün deneme biter ve ilk ücretli dönem başlar (T-118).
    /// Bir şube, bir personel (sahip). Havale kodları markaya sabittir.
    /// </summary>
    public static Subscription StartTrial(
        Guid id, Guid brandId, Guid planId, LocalDate today, int trialDays, TransferCodes codes, Instant now, Guid? trialCampaignId = null)
    {
        ArgumentNullException.ThrowIfNull(codes);
        var endsOn = today.PlusDays(trialDays);
        return new Subscription
        {
            Id = id,
            BrandId = brandId,
            PlanId = planId,
            BillingCycle = BillingCycle.Monthly,
            Status = SubscriptionStatus.Trialing,
            TrialEndsOn = endsOn,
            CurrentPeriodStart = today,
            CurrentPeriodEnd = endsOn,
            BranchCount = 1,
            StaffCount = 1,
            TransferCode = codes.Subscription,
            CreditTransferCode = codes.Credits,
            TrialCampaignId = trialCampaignId,
            CreatedUtc = now,
        };
    }

    /// <summary>Bu aboneliğe verilen deneme süresi (gün): kampanya veya sonradan değişen TrialDays ayarından bağımsız (T-188).</summary>
    public int TrialLengthDays() => TrialEndsOn is { } end && Status == SubscriptionStatus.Trialing ? Period.DaysBetween(CurrentPeriodStart, end) : 0;

    /// <summary>Deneme bitti mi (TrialEndsOn günü dahil biter).</summary>
    public bool IsTrialOver(LocalDate today) => Status == SubscriptionStatus.Trialing && TrialEndsOn is { } end && today >= end;

    /// <summary>Ödenmiş dönem bitti mi (bir sonraki dönem başladı, ödeme gelmedi).</summary>
    public bool IsPeriodOver(LocalDate today) => Status == SubscriptionStatus.Active && today > CurrentPeriodEnd;

    /// <summary>Sonraki dönem: deneme bitişinden veya geçerli dönem sonundan başlar.</summary>
    public (LocalDate Start, LocalDate End) NextPeriod()
    {
        var start = Status == SubscriptionStatus.Trialing && TrialEndsOn is { } trialEnd ? trialEnd : CurrentPeriodEnd.PlusDays(1);
        return (start, BillingCalendar.PeriodEnd(start, BillingCycle));
    }

    // Kural: durum-makinesi.md § 8 (Trialing → PastDue "deneme bitti, ödeme yok"; Active → PastDue "havale gelmedi")
    public Result MarkPastDue(LocalDate today)
    {
        if (!IsTrialOver(today) && !IsPeriodOver(today))
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        // Gecikme ödenmeyen dönemin başından (vade) sayılır; iş gecikse de hatırlatma süresi uzamaz.
        var (start, end) = NextPeriod();
        CurrentPeriodStart = start;
        CurrentPeriodEnd = end;
        Status = SubscriptionStatus.PastDue;
        PastDueSince = start;
        return Result.Success();
    }

    /// <summary>PastDue ise salt okunura geçeceği gün (PastDueSince + PastDueGraceDays).</summary>
    public LocalDate? ReadOnlyOn(int graceDays) =>
        Status == SubscriptionStatus.PastDue && PastDueSince is { } since ? since.PlusDays(graceDays) : null;

    // Kural: durum-makinesi.md § 8 (PastDue → ReadOnly "7 gün geçti")
    public Result MarkReadOnly(LocalDate today, int graceDays)
    {
        if (ReadOnlyOn(graceDays) is not { } due || today < due)
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        Status = SubscriptionStatus.ReadOnly;
        ReadOnlySince = today;
        return Result.Success();
    }

    // Kural: durum-makinesi.md § 8 (Trialing → Active "ödeme alındı"; PastDue → Active "havale eşleşti")
    public Result Activate(LocalDate periodStart, SubscriptionPaymentMethod method, BillingCycle? invoicedCycle = null)
    {
        if (Status is not (SubscriptionStatus.Trialing or SubscriptionStatus.PastDue))
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        BecomeActive(periodStart, method, invoicedCycle);
        return Result.Success();
    }

    // Kural: durum-makinesi.md § 8 (ReadOnly → Active "ödeme alındı"; salt okunur hemen kalkar)
    public Result Reactivate(LocalDate periodStart, SubscriptionPaymentMethod method, BillingCycle? invoicedCycle = null)
    {
        if (Status != SubscriptionStatus.ReadOnly)
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        BecomeActive(periodStart, method, invoicedCycle);
        return Result.Success();
    }

    /// <summary>
    /// Ödemenin durumu ne olursa olsun doğru geçişi seçer (Active iken yalnız ödeme yolu yazılır). Ödenen dönemin kesilmiş faturası varsa
    /// <paramref name="invoicedCycle"/> onun fatura dönemidir: plan fatura kesildikten sonra değiştiyse ödenen dönem uzamaz (T-192).
    /// </summary>
    public Result RecordPayment(LocalDate periodStart, SubscriptionPaymentMethod method, Instant now, BillingCycle? invoicedCycle = null)
    {
        if (Status != SubscriptionStatus.Cancelled)
        {
            // Plan seçmeden gönderilen havale eşleştiyse deneme planı ödenmiş, yani seçilmiştir.
            PlanSelectedUtc ??= now;
        }

        if (Status == SubscriptionStatus.Active)
        {
            PaymentMethod = method;
            return Result.Success();
        }

        return Status == SubscriptionStatus.ReadOnly ? Reactivate(periodStart, method, invoicedCycle) : Activate(periodStart, method, invoicedCycle);
    }

    // Kural: durum-makinesi.md § 8 (ReadOnly → Cancelled "salon iptal / 30 gün"; Active → Cancelled "dönem sonunda iptal")
    public Result Cancel(LocalDate today, Instant now)
    {
        if (Status is not (SubscriptionStatus.ReadOnly or SubscriptionStatus.Active))
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        Status = SubscriptionStatus.Cancelled;
        CancelledUtc = now;
        CancelledOn = today;
        CancelAtPeriodEnd = false;
        return Result.Success();
    }

    /// <summary>
    /// İşletmeyi kapatma talebi onaylandı (durum-makinesi.md § 8, R1 / T-179): deneme, aktif, gecikmiş ve salt okunur abonelik hemen
    /// Cancelled olur. Zaten Cancelled ise değişmez (false döner).
    /// </summary>
    public bool CloseOnRequest(LocalDate today, Instant now)
    {
        // Kural: durum-makinesi.md § 10 — askıdaki marka da kapatma talebiyle iptal edilip arşive geçer; süre yeniden işler.
        Resume(today);
        if (Status == SubscriptionStatus.Cancelled)
        {
            return false;
        }

        Status = SubscriptionStatus.Cancelled;
        CancelledUtc = now;
        CancelledOn = today;
        CancelAtPeriodEnd = false;
        return true;
    }

    /// <summary>Salt okunurda ReadOnlyToCancelledDays doldu mu.</summary>
    public bool IsReadOnlyExpired(LocalDate today, int readOnlyToCancelledDays) =>
        Status == SubscriptionStatus.ReadOnly && ReadOnlySince is { } since && today >= since.PlusDays(readOnlyToCancelledDays);

    /// <summary>İptalden CancelledArchiveDays geçti ve marka henüz arşive alınmadı mı.</summary>
    public bool IsDueForArchive(LocalDate today, int cancelledArchiveDays) =>
        Status == SubscriptionStatus.Cancelled && BrandArchivedUtc is null && CancelledOn is { } on && today >= on.PlusDays(cancelledArchiveDays);

    public void MarkBrandArchived(Instant now)
    {
        if (Status != SubscriptionStatus.Cancelled)
        {
            throw new DomainException("Yalnız iptal edilen aboneliğin markası arşive alınır.");
        }

        BrandArchivedUtc ??= now;
    }

    /// <summary>Arşivden deletionDays geçti ve markanın verisi henüz anonimleştirilmedi mi (E5).</summary>
    public bool IsDueForBrandDataErasure(Instant now, int deletionDays) =>
        BrandArchivedUtc is { } archived && BrandDataErasedUtc is null && now >= archived + Duration.FromDays(deletionDays);

    public void MarkBrandDataErased(Instant now)
    {
        if (BrandArchivedUtc is null)
        {
            throw new DomainException("Yalnız arşivlenen markanın verisi anonimleştirilir.");
        }

        BrandDataErasedUtc ??= now;
    }

    /// <summary>Deneme bitişine noticeDays veya daha az kaldı ve uyarı henüz yazılmadı mı (bildirimler.md owner.trial_ending).</summary>
    public bool IsDueForTrialEndingNotice(LocalDate today, int noticeDays) =>
        Status == SubscriptionStatus.Trialing && TrialEndingNotifiedUtc is null && TrialEndsOn is { } end
        && today >= end.PlusDays(-noticeDays) && today < end;

    public void MarkTrialEndingNotified(Instant now) => TrialEndingNotifiedUtc ??= now;

    /// <summary>Salt okunura noticeDays veya daha az kaldı ve hatırlatma bu gecikme döneminde yazılmadı mı (brif C3).</summary>
    public bool IsDueForReadOnlyNotice(LocalDate today, int graceDays, int noticeDays) =>
        ReadOnlySoonNotifiedUtc is null && ReadOnlyOn(graceDays) is { } due && today >= due.PlusDays(-noticeDays) && today < due;

    public void MarkReadOnlySoonNotified(Instant now) => ReadOnlySoonNotifiedUtc ??= now;

    /// <summary>İptal edildi, markanın arşivine noticeDays veya daha az kaldı ve uyarı yazılmadı mı (brif C5).</summary>
    public bool IsDueForArchiveNotice(LocalDate today, int cancelledArchiveDays, int noticeDays) =>
        Status == SubscriptionStatus.Cancelled && BrandArchivedUtc is null && ArchiveSoonNotifiedUtc is null && ArchivesOn(cancelledArchiveDays) is { } on
        && today >= on.PlusDays(-noticeDays) && today < on;

    public void MarkArchiveSoonNotified(Instant now) => ArchiveSoonNotifiedUtc ??= now;

    /// <summary>İptal edildiyse markanın arşive alınacağı gün (CancelledOn + CancelledArchiveDays).</summary>
    public LocalDate? ArchivesOn(int cancelledArchiveDays) =>
        Status == SubscriptionStatus.Cancelled && CancelledOn is { } on ? on.PlusDays(cancelledArchiveDays) : null;

    /// <summary>Faturalanan şube ve personel sayısı (fatura kesilirken güncellenir).</summary>
    public void UpdateCounts(int branchCount, int staffCount)
    {
        BranchCount = Math.Max(0, branchCount);
        StaffCount = Math.Max(0, staffCount);
    }

    private void BecomeActive(LocalDate periodStart, SubscriptionPaymentMethod method, BillingCycle? invoicedCycle)
    {
        // Gecikme dönem başından sayılır; aradaki fark, ödenmeyen dönemde askıda geçen gündür (K3) ve dönem sonuna eklenir.
        var pausedDays = PastDueSince is { } since && periodStart == CurrentPeriodStart ? Math.Max(0, Period.DaysBetween(periodStart, since)) : 0;
        Status = SubscriptionStatus.Active;
        CurrentPeriodStart = periodStart;
        CurrentPeriodEnd = BillingCalendar.PeriodEnd(periodStart, invoicedCycle ?? BillingCycle).PlusDays(pausedDays);
        TrialEndsOn = null;
        PastDueSince = null;
        ReadOnlySince = null;
        ReadOnlySoonNotifiedUtc = null;
        PaymentMethod = method;
    }
}

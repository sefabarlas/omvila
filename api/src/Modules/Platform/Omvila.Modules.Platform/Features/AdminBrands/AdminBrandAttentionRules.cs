using NodaTime;
using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>Dikkat işareti kuralları (dilim-12 § Dikkat işaretleri, KK7; T-185). Saklanmaz, her okumada hesaplanır.</summary>
internal static class AdminBrandAttentionRules
{
    /// <summary>"Son 7 gün" penceresi (dilim-12; ayar değil, işaretin tanımı).</summary>
    public const int RecentDays = 7;

    /// <summary>"Randevu düştü" karşılaştırmasının önceki hafta sayısı (dilim-12; işaretin tanımı).</summary>
    public const int PriorWeeks = 4;

    // Kural: sözleşme AdminBrandAttention.days — son etkinlik 30 günden eskiyse gün dönmez.
    private const int KnownActivityDays = 30;

    // Kural: sözleşme adminGetOverview, T-116 (7).
    private const int TrialEndingDays = 3;

    /// <summary>İşaretler, aciliyete göre; askıdaki ve arşivdeki markada boş.</summary>
    public static IReadOnlyList<AdminBrandAttention> Evaluate(
        AdminBrandSignals brand, LocalDate today, int stalledOnboardingDays, BrandAttentionOptions thresholds)
    {
        if (!IsWatched(brand.BrandStatus))
        {
            return [];
        }

        AdminBrandAttention?[] found =
        [
            brand.PastDueDays is { } late ? new("PastDue", Days: late) : null,
            IsTrialEnding(brand.TrialDaysLeft) ? new("TrialEnding", Days: brand.TrialDaysLeft, HasAppointments: brand.HasAppointments) : null,
            AreCreditsDepleted(brand.CreditBalance, brand.SubscriptionStatus) ? new("CreditsDepleted") : null,
            StalledOnboarding(brand, today, stalledOnboardingDays),
            Inactive(brand, today, thresholds),
            AppointmentDrop(brand, thresholds),
            MessagesFailing(brand, thresholds),
        ];
        return [.. found.OfType<AdminBrandAttention>()];
    }

    /// <summary>İşaret yalnız kurulumdaki ve etkin markada hesaplanır.</summary>
    public static bool IsWatched(string brandStatus) => brandStatus is "Active" or "Onboarding";

    public static bool IsTrialEnding(int? trialDaysLeft) => trialDaysLeft <= TrialEndingDays;

    public static bool AreCreditsDepleted(int balance, SubscriptionStatus status) =>
        balance <= 0 && status is SubscriptionStatus.Trialing or SubscriptionStatus.Active or SubscriptionStatus.PastDue;

    private static AdminBrandAttention? StalledOnboarding(AdminBrandSignals brand, LocalDate today, int stalledOnboardingDays)
    {
        var days = DaysBetween(brand.SignedUpOn, today);
        if (days < stalledOnboardingDays || (brand.HasWorkingHours && brand.HasServices))
        {
            return null;
        }

        var missing = new List<string>(2);
        if (!brand.HasWorkingHours)
        {
            missing.Add("WorkingHours");
        }

        if (!brand.HasServices)
        {
            missing.Add("Services");
        }

        return new("StalledOnboarding", Days: days, MissingSteps: missing);
    }

    // Kayıt da etkinliktir: oturum kaydı bulunmayan yeni marka, kaydından InactiveDays geçmeden işaret almaz.
    private static AdminBrandAttention? Inactive(AdminBrandSignals brand, LocalDate today, BrandAttentionOptions thresholds)
    {
        var last = brand.LastActiveOn is { } active ? LocalDate.Max(active, brand.SignedUpOn) : brand.SignedUpOn;
        var days = DaysBetween(last, today);
        return days < thresholds.InactiveDays ? null : new("Inactive", Days: days > KnownActivityDays ? null : days);
    }

    private static AdminBrandAttention? AppointmentDrop(AdminBrandSignals brand, BrandAttentionOptions thresholds)
    {
        var average = (double)brand.PriorAppointments / PriorWeeks;
        return average >= thresholds.AppointmentDropMinWeekly
            && brand.RecentAppointments * 100L * PriorWeeks < (long)thresholds.AppointmentDropPercent * brand.PriorAppointments
            ? new("AppointmentDrop", RecentAppointmentCount: brand.RecentAppointments, WeeklyAppointmentAverage: average)
            : null;
    }

    private static AdminBrandAttention? MessagesFailing(AdminBrandSignals brand, BrandAttentionOptions thresholds) =>
        brand.FailedMessages >= thresholds.FailedMessageMinCount
        && brand.FailedMessages * 100L >= (long)thresholds.FailedMessagePercent * brand.AttemptedMessages
            ? new("MessagesFailing", FailedMessageCount: brand.FailedMessages, AttemptedMessageCount: brand.AttemptedMessages)
            : null;

    private static int DaysBetween(LocalDate from, LocalDate to) => Period.DaysBetween(from, to);
}

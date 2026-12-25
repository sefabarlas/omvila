using System.Text.Json.Serialization;
using NodaTime;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>Sözleşme AdminBrandDetail (telefonlar maskeli).</summary>
internal sealed record AdminBrandDetail(
    Guid Id,
    string Name,
    string Slug,
    string IndustryCode,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? City,
    string BrandStatus,
    Instant CreatedUtc,
    Uri BookingUrl,
    AdminBrandDetail.OwnerInfo Owner,
    IReadOnlyList<AdminBrandDetail.BranchRef> Branches,
    int ActiveStaffCount,
    int CustomerCount,
    int GoogleCalendarConnectedStaffCount,
    AdminBrandDetail.SmsSenderInfo SmsSender,
    AdminBrandDetail.SubscriptionCard Subscription,
    AdminBrandDetail.CreditsCard Credits,
    AdminBrandDetail.AppointmentsCard AppointmentsThisMonth,
    IReadOnlyList<AdminCreditTransaction> RecentCreditTransactions,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] AdminBrandDetail.OnboardingCard? Onboarding,
    AdminBrandDetail.TimelineCard Timeline,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] AdminBrandDetail.LastSignInInfo? LastSignIn,
    IReadOnlyList<AdminBrandAttention> Attention,
    bool HasBrandEmail,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] AdminBrandDetail.SuspensionCard? Suspension,
    AdminBrandDetail.SuspensionImpactCard SuspensionImpact,
    string Version)
{
    /// <summary>"Sahip" (telefon maskeli).</summary>
    internal sealed record OwnerInfo(string FullName, string PhoneMasked);

    /// <summary>Sözleşme BranchRef.</summary>
    internal sealed record BranchRef(Guid Id, string Name);

    /// <summary>Sözleşme SmsSender.</summary>
    internal sealed record SmsSenderInfo(
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? Name,
        string Status,
        string EffectiveName,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Instant? SubmittedUtc,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Instant? DecidedUtc,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? RejectionReason);

    /// <summary>"ABONELİK" ve "ABONELİK ÖDEMESİ" kartları.</summary>
    internal sealed record SubscriptionCard(
        string Status,
        string PlanCode,
        string PlanName,
        string BillingCycle,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? PaymentMethod,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] LocalDate? TrialEndsOn,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] int? TrialDaysLeft,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] LocalDate? PastDueSince,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] LocalDate? ReadOnlyOn,
        string TransferCode,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Guid? PendingNoticeId,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Instant? PendingNoticeNotifiedUtc);

    /// <summary>"Kurulum" kartı (sözleşme AdminBrandOnboarding).</summary>
    internal sealed record OnboardingCard(OnboardingSteps Checklist, bool CanTakeBookings);

    /// <summary>Sözleşme OnboardingChecklist.</summary>
    internal sealed record OnboardingSteps(int CompletedCount, int TotalCount, IReadOnlyList<OnboardingStepState> Steps);

    /// <summary>Kurulum adımı.</summary>
    internal sealed record OnboardingStepState(string Key, bool Done);

    /// <summary>"Zaman çizelgesi"; gerçekleşmeyen adım null.</summary>
    internal sealed record TimelineCard(
        Instant SignedUpUtc,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Instant? FirstServiceUtc,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Instant? FirstAppointmentUtc,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Instant? FirstOnlineAppointmentUtc,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Instant? FirstSubscriptionPaymentUtc);

    /// <summary>"Marka durumu" kartı, süren askı (sözleşme AdminBrandSuspension).</summary>
    internal sealed record SuspensionCard(
        Instant SuspendedUtc,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? SuspendedByName,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] bool? NoticeGiven,
        string MessageToBrand,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? Reason,
        int UnmarkedAppointmentCount);

    /// <summary>"Markayı askıya al" penceresinin sayıları (sözleşme AdminBrandSuspensionImpact).</summary>
    internal sealed record SuspensionImpactCard(int UpcomingAppointmentCount, int PendingAppointmentCount);

    /// <summary>"Son giriş".</summary>
    internal sealed record LastSignInInfo(Instant SignedInUtc, string FullName);

    /// <summary>"KONTÖR 1.240 · tahmini 26 gün yeter".</summary>
    internal sealed record CreditsCard(int Balance, [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] int? EstimatedDaysLeft);

    /// <summary>"BU AY RANDEVU 412 · %61'i online".</summary>
    internal sealed record AppointmentsCard(int Count, [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] double? OnlinePercent);
}

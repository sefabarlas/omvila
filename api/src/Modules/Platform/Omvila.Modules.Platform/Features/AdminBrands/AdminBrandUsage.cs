using NodaTime;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>Sözleşme AdminBrandUsage ("Kullanım" sekmesi); yalnız sayılar.</summary>
internal sealed record AdminBrandUsage(
    IReadOnlyList<AdminBrandUsage.Week> Weeks,
    IReadOnlyList<AdminBrandUsage.FeatureUsage> Features,
    AdminBrandUsage.Undelivered UndeliveredMessages)
{
    /// <summary>Sözleşme AdminBrandUsageWeek.</summary>
    internal sealed record Week(LocalDate WeekStart, int AppointmentCount, int OnlineCount);

    /// <summary>Sözleşme AdminBrandFeatureUsage.</summary>
    internal sealed record FeatureUsage(string Feature, bool InUse, bool Configured, int Count);

    /// <summary>Sözleşme AdminBrandUsage.undeliveredMessages.</summary>
    internal sealed record Undelivered(int AttemptedCount, int UndeliveredCount, IReadOnlyList<UndeliveredGroup> Reasons);

    /// <summary>Sözleşme AdminUndeliveredMessageGroup.</summary>
    internal sealed record UndeliveredGroup(string Reason, string Channel, int Count, Instant LastOccurredUtc);
}

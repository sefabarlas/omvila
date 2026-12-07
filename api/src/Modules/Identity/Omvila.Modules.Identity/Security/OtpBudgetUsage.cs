using NodaTime;

namespace Omvila.Modules.Identity.Security;

/// <summary>Bütçe sayımı (<see cref="OtpBudget.LoadAsync"/>).</summary>
internal sealed class OtpBudgetUsage
{
    public int HourCount { get; init; }

    public Instant? HourOldest { get; init; }

    public int DayCount { get; init; }

    public Instant? DayOldest { get; init; }
}

using NodaTime;

namespace Omvila.Modules.Sales.Features.Packages;

/// <summary>Sözleşme PackageSessionUsageView.</summary>
internal sealed record PackageSessionUsageView(
    Guid UsageId,
    Guid AppointmentId,
    string ServiceName,
    string? StaffName,
    Instant AppointmentStartUtc,
    Instant UsedUtc,
    bool IsNoShow,
    Instant? RevertedUtc,
    string? RevertReason);

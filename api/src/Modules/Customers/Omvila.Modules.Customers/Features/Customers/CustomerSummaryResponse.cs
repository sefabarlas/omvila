using Omvila.Modules.Notifications.Contracts;
using NodaTime;
using Omvila.Modules.Customers.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.Features.Customers;

/// <summary>
/// Sözleşme CustomerSummary. <see cref="Phone"/> yalnız tam numara gösterilebiliyorsa yazılır. Yaklaşan randevu, son ziyaretin
/// gelmedi günü ve "Paketli" etiketi <see cref="CustomerSummaryDetails"/> ile doldurulur.
/// </summary>
internal sealed record CustomerSummaryResponse(
    Guid Id,
    string FullName,
    string? Phone,
    string? PhoneMasked,
    int? BirthYear,
    int VisitCount,
    int NoShowCount,
    LocalDate? LastVisitOn,
    Instant? NextAppointmentUtc,
    Money TotalSpent,
    bool IsNew,
    bool IsNoShowRisk,
    IReadOnlyList<string> Tags,
    string? Notes,
    LocalDate? LastVisitNoShowOn = null,
    CustomerLastNotification? LastNotification = null,
    MessageChannel? MessageChannel = null);

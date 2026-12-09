using NodaTime;

namespace Omvila.Modules.Customers.Features.Rebook;

/// <summary>Sözleşme RebookDueCustomer. Telefon tam döner: uç customer.phone.view ister.</summary>
internal sealed record RebookDueCustomer(
    Guid Id,
    string FullName,
    string Phone,
    int VisitCount,
    LocalDate LastVisitOn,
    int UsualIntervalDays,
    int OverdueDays,
    IReadOnlyList<string> LastServiceNames,
    IReadOnlyList<string> LastStaffNames);

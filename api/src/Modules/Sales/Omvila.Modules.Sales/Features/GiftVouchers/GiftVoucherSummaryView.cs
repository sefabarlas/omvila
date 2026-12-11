using NodaTime;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>Sözleşme GiftVoucherSummary.</summary>
internal sealed record GiftVoucherSummaryView(
    Guid Id,
    string Code,
    string DisplayCode,
    Guid BranchId,
    string BranchName,
    Money Amount,
    Money Balance,
    Instant SoldUtc,
    LocalDate ExpiresOn,
    CustomerRefView? Purchaser,
    string Status,
    string Version);

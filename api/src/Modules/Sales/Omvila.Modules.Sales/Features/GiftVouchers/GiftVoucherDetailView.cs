using NodaTime;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>Sözleşme GiftVoucherDetail (GiftVoucherSummary + satış ve kullanım bilgisi).</summary>
internal sealed record GiftVoucherDetailView(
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
    string Version,
    string PaymentMethod,
    string? SoldByName,
    Instant? CancelledUtc,
    string? CancelledByName,
    string? CancelReason,
    IReadOnlyList<GiftVoucherRedemptionView> Redemptions);

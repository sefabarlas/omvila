using NodaTime;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>Sözleşme GiftVoucherRedemptionView.</summary>
internal sealed record GiftVoucherRedemptionView(
    Guid Id, Guid AppointmentId, Guid BranchId, Money Amount, Instant RedeemedUtc, CustomerRefView? Customer, IReadOnlyList<string> ServiceNames);

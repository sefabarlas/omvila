using Omvila.Modules.Sales.Features.Packages;

namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>Sözleşme GiftVoucherSaleRequest ("Hediye çeki sat").</summary>
internal sealed record GiftVoucherSaleRequest(Guid? BranchId, MoneyInput? Amount, int? ValidityDays, string? PaymentMethod, Guid? PurchaserCustomerId);

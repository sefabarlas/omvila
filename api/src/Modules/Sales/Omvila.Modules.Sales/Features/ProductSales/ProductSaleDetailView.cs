using NodaTime;
using Omvila.Modules.Sales.Features.Cash;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>Sözleşme ProductSaleDetail.</summary>
internal sealed record ProductSaleDetailView(
    Guid Id,
    Guid BranchId,
    CustomerRefView? Customer,
    Guid? AppointmentId,
    Guid? SellerStaffId,
    string? SellerName,
    Instant SoldUtc,
    string? SoldByName,
    Money Total,
    Money? ReturnedAmount,
    string Status,
    IReadOnlyList<ProductSaleLineView> Lines,
    IReadOnlyList<CashPaymentView> Payments,
    IReadOnlyList<ProductReturnView> Returns,
    string Version);

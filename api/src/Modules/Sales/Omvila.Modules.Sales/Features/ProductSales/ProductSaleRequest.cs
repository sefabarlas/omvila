namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>Sözleşme ProductSaleRequest ("Ürün sat").</summary>
internal sealed record ProductSaleRequest(
    Guid? BranchId, Guid? CustomerId, Guid? SellerStaffId, IReadOnlyList<ProductLineRequest>? Lines, IReadOnlyList<ProductPaymentRequest>? Payments);

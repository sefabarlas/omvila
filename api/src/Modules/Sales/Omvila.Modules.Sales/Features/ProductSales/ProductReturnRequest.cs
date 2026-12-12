namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>Sözleşme ProductReturnRequest ("Ürün iadesi").</summary>
internal sealed record ProductReturnRequest(IReadOnlyList<ProductReturnLineRequest>? Lines, bool? Restock, string? Reason);

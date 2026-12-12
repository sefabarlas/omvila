namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme StockCountRequest (StokSayimi).</summary>
internal sealed record StockCountRequest(Guid? BranchId, string? Note, IReadOnlyList<StockCountLineRequest>? Lines);

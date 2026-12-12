namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme StockCountLineRequest.</summary>
internal sealed record StockCountLineRequest(Guid? ProductId, int? CountedQuantity);

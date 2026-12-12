namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme StockCountLineView.</summary>
internal sealed record StockCountLineView(Guid ProductId, string ProductName, int ExpectedQuantity, int CountedQuantity, int Delta);

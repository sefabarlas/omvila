using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>Sözleşme ProductSaleLineView.</summary>
internal sealed record ProductSaleLineView(Guid Id, Guid ProductId, string Name, Money UnitPrice, int Quantity, int ReturnedQuantity, Money LineTotal);

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>Sözleşme ProductReturnLineRequest.</summary>
internal sealed record ProductReturnLineRequest(Guid? LineId, int? Quantity);

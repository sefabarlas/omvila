namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme StockMovementRequest (StokHareketi penceresi).</summary>
internal sealed record StockMovementRequest(Guid? BranchId, string? Kind, int? Quantity, string? Note);

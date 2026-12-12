namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme ProductInitialStock.</summary>
internal sealed record ProductInitialStockRequest(Guid? BranchId, int? Quantity);

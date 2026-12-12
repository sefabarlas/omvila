using NodaTime;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme StockCountResult.</summary>
internal sealed record StockCountResultView(Guid Id, Guid BranchId, Instant CountedUtc, string? CountedByName, IReadOnlyList<StockCountLineView> Lines);

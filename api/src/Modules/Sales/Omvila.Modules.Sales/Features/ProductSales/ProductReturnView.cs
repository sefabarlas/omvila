using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>Sözleşme ProductReturnView.</summary>
internal sealed record ProductReturnView(
    Guid Id, Money Amount, bool Restock, string Reason, string? ByName, Instant ReturnedUtc, IReadOnlyList<ProductReturnLineView> Lines);

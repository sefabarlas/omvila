using NodaTime;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme ProductStockMovementView. Kaydeden kullanıcının adı marka bağlamında okunamadığından boş döner.</summary>
internal sealed record ProductStockMovementView(
    Guid Id, string Kind, int Delta, Instant OccurredUtc, string? ByName, string? Note, Guid? ProductSaleId, bool IsWalkInSale);

using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme ProductListSummary (Urunler üst blokları).</summary>
internal sealed record ProductListSummaryView(
    int ActiveCount,
    int StockQuantity,
    int SoldThisMonthQuantity,
    Money SoldThisMonthAmount,
    int LowStockCount,
    int OutOfStockCount,
    Instant? LastCountedUtc,
    string? LastCountedByName);

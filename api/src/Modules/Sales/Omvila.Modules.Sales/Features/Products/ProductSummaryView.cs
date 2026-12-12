using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme ProductSummary (stok ve "bu ay satılan" istenen şube içindir).</summary>
internal sealed record ProductSummaryView(
    Guid Id,
    string Name,
    string? Manufacturer,
    string? Barcode,
    Money Price,
    decimal? SaleCommissionPercent,
    int LowStockThreshold,
    bool IsActive,
    int StockQuantity,
    string StockStatus,
    int SoldThisMonthQuantity,
    string Version);

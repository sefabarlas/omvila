using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme ProductDetail: özet + şube + son hareketler (yeniden eskiye).</summary>
internal sealed record ProductDetailView(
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
    string Version,
    Guid BranchId,
    IReadOnlyList<ProductStockMovementView> Movements);

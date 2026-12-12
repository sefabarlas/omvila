using Omvila.Modules.Sales.Features.Packages;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme ProductCreateRequest ("Ürün ekle").</summary>
internal sealed record ProductCreateRequest(
    string? Name, string? Manufacturer, string? Barcode, MoneyInput? Price, decimal? SaleCommissionPercent, int? LowStockThreshold,
    ProductInitialStockRequest? InitialStock);

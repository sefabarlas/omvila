using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>Ürün alanlarının yazımı; <c>Has*</c> alanın istekte bulunduğunu (null ile temizlemeyi) ayırır.</summary>
internal sealed record ProductDraft(
    bool HasName = false,
    string? Name = null,
    bool HasManufacturer = false,
    string? Manufacturer = null,
    bool HasBarcode = false,
    string? Barcode = null,
    bool HasPrice = false,
    Money? Price = null,
    bool HasSaleCommissionPercent = false,
    decimal? SaleCommissionPercent = null,
    int? LowStockThreshold = null);

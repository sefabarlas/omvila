namespace Omvila.Modules.Sales.DemoData;

/// <summary>Demo ürünü (dilim-11 § Demo verisi): ad, ürün markası, barkod, fiyat (kuruş), satış primi, azalma eşiği.</summary>
/// <param name="Name">Ad.</param>
/// <param name="Manufacturer">Ürün markası.</param>
/// <param name="Barcode">Barkod.</param>
/// <param name="PriceMinor">Fiyat (kuruş).</param>
/// <param name="SaleCommissionPercent">Ürüne özel satış primi; yoksa personel oranı.</param>
/// <param name="LowStockThreshold">Azalma eşiği.</param>
public sealed record DemoProduct(
    string Name, string? Manufacturer, string? Barcode, long PriceMinor, decimal? SaleCommissionPercent, int LowStockThreshold);

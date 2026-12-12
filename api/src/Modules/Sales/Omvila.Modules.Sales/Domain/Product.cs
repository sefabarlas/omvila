using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Ürün (alan-modeli.md § Product; dilim-11, C3). Katalog ve fiyat marka genelidir; stok şube başına defterden
/// (<see cref="ProductStockMovement"/>) hesaplanır. Ürün silinmez, arşivlenir (<see cref="IsActive"/> = false): arşivdeki ürün satılamaz.
/// Ad ve barkodun marka içinde benzersizliği çağıranda (veritabanı sorgusu) denetlenir.
/// </summary>
internal sealed class Product
{
    public const int NameMaxLength = 120;
    public const int ManufacturerMaxLength = 60;
    public const int BarcodeMaxLength = 40;

    private Product()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public string Name { get; private set; } = string.Empty;

    /// <summary>"Ürün markası" (üretici).</summary>
    public string? Manufacturer { get; private set; }

    public string? Barcode { get; private set; }

    public long PriceMinor { get; private set; }

    public string CurrencyCode { get; private set; } = string.Empty;

    /// <summary>Ürüne özel satış primi; null ise satan personelin oranı.</summary>
    public decimal? SaleCommissionPercentOverride { get; private set; }

    public int LowStockThreshold { get; private set; }

    public bool IsActive { get; private set; }

    public Instant CreatedUtc { get; private set; }

    public uint Version { get; private set; }

    public Currency Currency => Enum.TryParse<Currency>(CurrencyCode, out var c) ? c : PlatformDefaults.DefaultCurrency;

    public Money Price => new(PriceMinor, Currency);

    /// <summary>
    /// "Ürün ekle": ad 1–120, ürün markası ≤ 60, barkod ≤ 40, fiyat sıfırdan büyük, prim 0–100, eşik ≥ 0 (verilmezse
    /// <see cref="PlatformDefaults.ProductDefaultLowStockThreshold"/>); değilse 400 validation_failed.
    /// </summary>
    // Kural: dilim-11 kabul kriteri 1; sureler-ve-ayarlar.md § Ürün satışı ve stok
    public static Result<Product> Create(IIdGenerator ids, Guid brandId, ProductDraft draft, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        ArgumentNullException.ThrowIfNull(draft);
        var product = new Product
        {
            Id = ids.New(),
            BrandId = brandId,
            IsActive = true,
            CreatedUtc = now,
            LowStockThreshold = PlatformDefaults.ProductDefaultLowStockThreshold,
        };
        var applied = product.Apply(draft with { HasPrice = true });
        return applied.IsSuccess ? product : applied.Error;
    }

    /// <summary>Düzenleme: yalnız taslakta işaretli alanlar değişir; kurallar <see cref="Create"/> ile aynı.</summary>
    // Kural: sözleşme manageUpdateProduct
    public Result Update(ProductDraft draft)
    {
        ArgumentNullException.ThrowIfNull(draft);
        return Apply(draft);
    }

    /// <summary>"Arşivle" (false) veya arşivden çıkar (true).</summary>
    // Kural: dilim-11 kabul kriteri 10
    public void SetActive(bool active) => IsActive = active;

    /// <summary>Stok durumu: ≤ 0 Tükendi, ≤ eşik Azaldı, değilse Stokta.</summary>
    // Kural: dilim-11 kabul kriteri 7
    public static ProductStockStatus StatusFor(int stock, int lowStockThreshold) =>
        stock <= 0 ? ProductStockStatus.Out : stock <= lowStockThreshold ? ProductStockStatus.Low : ProductStockStatus.InStock;

    /// <summary>Ad karşılaştırması için biçim: kırpılmış, küçük harf (Türkçe kültür).</summary>
    public static string NameKey(string name) => name.Trim().ToLower(System.Globalization.CultureInfo.GetCultureInfo("tr-TR"));

    private Result Apply(ProductDraft draft)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var name = draft.HasName ? ReadName(draft.Name, errors) : Name;
        var manufacturer = draft.HasManufacturer ? Clean(draft.Manufacturer) : Manufacturer;
        if (manufacturer is { Length: > ManufacturerMaxLength })
        {
            errors["manufacturer"] = ["too_long"];
        }

        var barcode = draft.HasBarcode ? Clean(draft.Barcode) : Barcode;
        if (barcode is { Length: > BarcodeMaxLength })
        {
            errors["barcode"] = ["too_long"];
        }

        ValidateNumbers(draft, errors);
        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        Name = name!;
        Manufacturer = manufacturer;
        Barcode = barcode;
        if (draft.HasPrice)
        {
            PriceMinor = draft.Price!.Value.AmountMinor;
            CurrencyCode = draft.Price.Value.Currency.ToString();
        }

        if (draft.HasSaleCommissionPercent)
        {
            SaleCommissionPercentOverride = draft.SaleCommissionPercent;
        }

        if (draft.LowStockThreshold is { } threshold)
        {
            LowStockThreshold = threshold;
        }

        return Result.Success();
    }

    private static string? ReadName(string? value, Dictionary<string, string[]> errors)
    {
        var name = value?.Trim();
        if (string.IsNullOrEmpty(name))
        {
            errors["name"] = ["required"];
        }
        else if (name.Length > NameMaxLength)
        {
            errors["name"] = ["too_long"];
        }

        return name;
    }

    private static void ValidateNumbers(ProductDraft draft, Dictionary<string, string[]> errors)
    {
        if (draft.HasPrice && (draft.Price is not { } price || price.AmountMinor <= 0))
        {
            errors["price"] = [draft.Price is null ? "required" : "out_of_range"];
        }

        if (draft.HasSaleCommissionPercent && draft.SaleCommissionPercent is < 0m or > 100m)
        {
            errors["saleCommissionPercent"] = ["out_of_range"];
        }

        if (draft.LowStockThreshold is < 0)
        {
            errors["lowStockThreshold"] = ["out_of_range"];
        }
    }

    private static string? Clean(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();
}

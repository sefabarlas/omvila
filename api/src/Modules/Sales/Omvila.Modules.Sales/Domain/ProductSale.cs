using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Ürün satışı (alan-modeli.md § ProductSale; dilim-11, C3). Randevusuz ("Ürün sat") veya "Tamamla ve ödeme al"da randevuya bağlı yazılır.
/// Fiyat satış anındaki ürün fiyatıdır (indirim yok), ad kopyalanır. İade satış içinde tutulur (<see cref="ProductReturn"/>): adet satırın
/// kalanını aşamaz; bütün adetler iade edilince satış <see cref="ProductSaleStatus.Returned"/> olur. OMVILA para almaz: tahsilat salonundur.
/// </summary>
internal sealed class ProductSale
{
    public const int MaxLines = 20;
    public const int ReturnReasonMaxLength = 300;

    private readonly List<ProductSaleLine> _lines = [];
    private readonly List<ProductReturn> _returns = [];

    private ProductSale()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid BranchId { get; private set; }

    public Guid? BrandCustomerId { get; private set; }

    public Guid? AppointmentId { get; private set; }

    public Guid? SellerStaffId { get; private set; }

    public Instant SoldUtc { get; private set; }

    public Guid? SoldByUserId { get; private set; }

    public long TotalMinor { get; private set; }

    public string CurrencyCode { get; private set; } = string.Empty;

    public ProductSaleStatus Status { get; private set; }

    public uint Version { get; private set; }

    public IReadOnlyList<ProductSaleLine> Lines => _lines;

    public IReadOnlyList<ProductReturn> Returns => _returns;

    public Currency Currency => Enum.TryParse<Currency>(CurrencyCode, out var c) ? c : PlatformDefaults.DefaultCurrency;

    public Money Total => new(TotalMinor, Currency);

    public long ReturnedMinor => _returns.Sum(r => r.AmountMinor);

    /// <summary>
    /// Satış: 1–<see cref="MaxLines"/> satır, adet 1–<see cref="PlatformDefaults.ProductMaxLineQuantity"/>, aynı ürün iki satırda olamaz
    /// (400 validation_failed); arşivdeki ürün 409 product_unavailable (meta.productId). Para birimi ürünlerin para birimidir.
    /// </summary>
    // Kural: dilim-11 kabul kriteri 3, 4, 10; T-175 (8) fiyat satışta değişmez
    public static Result<ProductSale> Record(
        IIdGenerator ids, Guid brandId, Guid branchId, Guid? brandCustomerId, Guid? appointmentId, Guid? sellerStaffId,
        IReadOnlyList<(Product Product, int Quantity)> lines, Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        ArgumentNullException.ThrowIfNull(lines);
        if (Validate(lines) is { } invalid)
        {
            return invalid;
        }

        if (lines.FirstOrDefault(l => !l.Product.IsActive) is { Product: { } archived })
        {
            return Error.Conflict(ErrorCodes.ProductUnavailable, new Dictionary<string, object?>(StringComparer.Ordinal) { ["productId"] = archived.Id });
        }

        var currency = lines[0].Product.Currency;
        if (lines.Any(l => l.Product.Currency != currency))
        {
            throw new DomainException("Bir satışın ürünleri aynı para biriminde olmalı.");
        }

        var sale = new ProductSale
        {
            Id = ids.New(),
            BrandId = brandId,
            BranchId = branchId,
            BrandCustomerId = brandCustomerId,
            AppointmentId = appointmentId,
            SellerStaffId = sellerStaffId,
            SoldUtc = now,
            SoldByUserId = userId,
            CurrencyCode = currency.ToString(),
            Status = ProductSaleStatus.Recorded,
        };
        foreach (var (product, quantity) in lines)
        {
            sale._lines.Add(new ProductSaleLine(ids.New(), brandId, sale.Id, product.Id, product.Name, product.PriceMinor, quantity));
        }

        sale.TotalMinor = sale._lines.Sum(l => l.LineTotalMinor);
        return sale;
    }

    /// <summary>Satır kuralları (fiyatlandırmadan önce de kullanılır): sayı, adet ve tekrar.</summary>
    public static Error? Validate<T>(IReadOnlyList<(T Item, int Quantity)> lines)
        where T : notnull
    {
        ArgumentNullException.ThrowIfNull(lines);
        return lines.Count is 0 or > MaxLines
            ? Error.Validation("lines", lines.Count == 0 ? "required" : "too_many")
            : lines.Any(l => l.Quantity is < 1 or > PlatformDefaults.ProductMaxLineQuantity)
                ? Error.Validation("lines.quantity", "out_of_range")
                : lines.Select(l => l.Item).Distinct().Count() != lines.Count
                    ? Error.Validation("lines", "duplicate")
                    : null;
    }

    /// <summary>
    /// İade: neden zorunlu (≤ 300), en az bir satır, satır bu satışın olmalı, adet ≥ 1 (400 validation_failed); kalan adetten fazlası veya
    /// tümü iade edilmiş satış 409 invalid_state_transition. Tutar = Σ adet × birim fiyat. Stoka ekleme ve tahsilat işareti çağırandadır.
    /// </summary>
    // Kural: dilim-11 kabul kriteri 9; T-175 (7)
    public Result<ProductReturn> Return(
        IIdGenerator ids, IReadOnlyList<(Guid LineId, int Quantity)> lines, bool restock, string? reason, Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        ArgumentNullException.ThrowIfNull(lines);
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var cleaned = reason?.Trim();
        if (string.IsNullOrEmpty(cleaned))
        {
            errors["reason"] = ["required"];
        }
        else if (cleaned.Length > ReturnReasonMaxLength)
        {
            errors["reason"] = ["too_long"];
        }

        if (lines.Count == 0)
        {
            errors["lines"] = ["required"];
        }
        else if (lines.Select(l => l.LineId).Distinct().Count() != lines.Count || lines.Any(l => _lines.All(x => x.Id != l.LineId)))
        {
            errors["lines"] = ["invalid_format"];
        }
        else if (lines.Any(l => l.Quantity < 1))
        {
            errors["lines.quantity"] = ["out_of_range"];
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        if (Status == ProductSaleStatus.Returned || lines.Any(l => l.Quantity > _lines.Single(x => x.Id == l.LineId).RemainingQuantity))
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        var returned = new ProductReturn(ids.New(), BrandId, BranchId, Id, restock, cleaned!, userId, now);
        foreach (var (lineId, quantity) in lines)
        {
            var line = _lines.Single(x => x.Id == lineId);
            line.AddReturned(quantity);
            returned.AddLine(ids.New(), line, quantity);
        }

        _returns.Add(returned);
        Status = _lines.All(l => l.RemainingQuantity == 0) ? ProductSaleStatus.Returned : ProductSaleStatus.PartiallyReturned;
        return returned;
    }
}

using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Stok defteri satırı (alan-modeli.md § ProductStockMovement; C3). Şubedeki stok = Σ <see cref="Delta"/>; satır değişmez, düzeltme yeni
/// satırdır. Stok eksiye düşebilir (satış engellenmez).
/// </summary>
internal sealed class ProductStockMovement
{
    public const int NoteMaxLength = 200;

    private ProductStockMovement()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid ProductId { get; private set; }

    public Guid BranchId { get; private set; }

    public ProductStockMovementKind Kind { get; private set; }

    public int Delta { get; private set; }

    public Guid? ProductSaleId { get; private set; }

    public Guid? ProductSaleLineId { get; private set; }

    public Guid? StockCountId { get; private set; }

    public string? Note { get; private set; }

    public Guid? ByUserId { get; private set; }

    public Instant OccurredUtc { get; private set; }

    /// <summary>
    /// Elle hareket ("Stok girişi", "Salonda kullanıldı", "Fire"): adet 1–<see cref="PlatformDefaults.ProductMaxMovementQuantity"/>, not
    /// ≤ 200; değilse 400 validation_failed. Giriş artı, diğerleri eksi yazılır.
    /// </summary>
    // Kural: dilim-11 kabul kriteri 2
    public static Result<ProductStockMovement> Manual(
        IIdGenerator ids, Guid brandId, Guid productId, Guid branchId, ProductStockMovementKind kind, int quantity, string? note, Guid? userId, Instant now)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (kind is not (ProductStockMovementKind.Received or ProductStockMovementKind.Consumed or ProductStockMovementKind.Damaged))
        {
            errors["kind"] = ["invalid_format"];
        }

        if (quantity is < 1 or > PlatformDefaults.ProductMaxMovementQuantity)
        {
            errors["quantity"] = ["out_of_range"];
        }

        var cleaned = string.IsNullOrWhiteSpace(note) ? null : note.Trim();
        if (cleaned is { Length: > NoteMaxLength })
        {
            errors["note"] = ["too_long"];
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        var delta = kind == ProductStockMovementKind.Received ? quantity : -quantity;
        return Create(ids, brandId, productId, branchId, kind, delta, userId, now, note: cleaned);
    }

    /// <summary>Satış satırının stoktan düşümü.</summary>
    public static ProductStockMovement Sold(IIdGenerator ids, Guid brandId, ProductSale sale, ProductSaleLine line, Guid? userId, Instant now) =>
        Create(ids, brandId, line.ProductId, sale.BranchId, ProductStockMovementKind.Sold, -line.Quantity, userId, now, sale.Id, line.Id);

    /// <summary>İadede "Stoka geri ekle".</summary>
    public static ProductStockMovement Returned(
        IIdGenerator ids, Guid brandId, ProductSale sale, ProductSaleLine line, int quantity, Guid? userId, Instant now) =>
        Create(ids, brandId, line.ProductId, sale.BranchId, ProductStockMovementKind.Returned, quantity, userId, now, sale.Id, line.Id);

    /// <summary>Sayım düzeltmesi: sayılan − beklenen.</summary>
    public static ProductStockMovement Counted(
        IIdGenerator ids, Guid brandId, Guid productId, Guid branchId, Guid stockCountId, int delta, Guid? userId, Instant now)
    {
        var movement = Create(ids, brandId, productId, branchId, ProductStockMovementKind.Counted, delta, userId, now);
        movement.StockCountId = stockCountId;
        return movement;
    }

    private static ProductStockMovement Create(
        IIdGenerator ids, Guid brandId, Guid productId, Guid branchId, ProductStockMovementKind kind, int delta, Guid? userId, Instant now,
        Guid? saleId = null, Guid? saleLineId = null, string? note = null)
    {
        ArgumentNullException.ThrowIfNull(ids);
        if (delta == 0)
        {
            throw new DomainException("Stok hareketinin adedi sıfır olamaz.");
        }

        return new ProductStockMovement
        {
            Id = ids.New(),
            BrandId = brandId,
            ProductId = productId,
            BranchId = branchId,
            Kind = kind,
            Delta = delta,
            ProductSaleId = saleId,
            ProductSaleLineId = saleLineId,
            Note = note,
            ByUserId = userId,
            OccurredUtc = now,
        };
    }
}

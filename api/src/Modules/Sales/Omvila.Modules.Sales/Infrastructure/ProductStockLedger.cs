using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary>
/// Stok defterinin ortak işlemleri (alan-modeli.md § ProductStockMovement): ürün ve şube kilidi, şubedeki stok (Σ delta).
/// Çağıranın transaction'ında çalışır.
/// </summary>
internal static class ProductStockLedger
{
    /// <summary>
    /// Ürünlerin şubedeki defterini transaction sonuna kadar kilitler; aynı ürün ve şubeye yazan işlemler sıralı yürür. Kilitlenme olmasın
    /// diye kimlik sırasıyla alınır.
    /// </summary>
    public static async Task LockAsync(SalesDbContext db, Guid branchId, IEnumerable<Guid> productIds, CancellationToken ct)
    {
        foreach (var productId in productIds.Distinct().Order())
        {
            var key = $"stock:{productId}:{branchId}";
            await db.Database.ExecuteSqlInterpolatedAsync($"SELECT pg_advisory_xact_lock(hashtextextended({key}, 0))", ct);
        }
    }

    /// <summary>Ürün kataloğu yazımını (ad ve barkod benzersizliği) markada sıraya koyar.</summary>
    public static async Task LockCatalogAsync(SalesDbContext db, Guid brandId, CancellationToken ct)
    {
        var key = $"products:{brandId}";
        await db.Database.ExecuteSqlInterpolatedAsync($"SELECT pg_advisory_xact_lock(hashtextextended({key}, 0))", ct);
    }

    /// <summary>Şubedeki stoklar; hareketi olmayan ürün sözlükte yoktur (0).</summary>
    public static async Task<Dictionary<Guid, int>> StocksAsync(SalesDbContext db, Guid brandId, Guid branchId, IReadOnlyCollection<Guid>? productIds, CancellationToken ct)
    {
        var query = db.ProductStockMovements.AsNoTracking().Where(m => m.BrandId == brandId && m.BranchId == branchId);
        if (productIds is not null)
        {
            var ids = productIds.ToList();
            query = query.Where(m => ids.Contains(m.ProductId));
        }

        return await query.GroupBy(m => m.ProductId).Select(g => new { g.Key, Sum = g.Sum(m => m.Delta) }).ToDictionaryAsync(x => x.Key, x => x.Sum, ct);
    }
}

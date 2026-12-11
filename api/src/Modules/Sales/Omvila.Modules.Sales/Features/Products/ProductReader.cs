using System.Globalization;
using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>
/// Ürün okuma modeli (sözleşme manageListProducts, manageGetProduct). Katalog marka genelidir; stok, durum ve "bu ay satılan" istenen
/// şube içindir ve defterden hesaplanır. Bir salonun kataloğu küçük olduğundan süzgeç, arama ve sıralama bellekte yapılır.
/// </summary>
internal sealed class ProductReader(SalesDbContext db, ITenantQueries tenants, IClock clock)
{
    public const int MovementCount = 20;
    private static readonly CultureInfo Turkish = CultureInfo.GetCultureInfo("tr-TR");
    private static readonly StringComparer NameOrder = StringComparer.Create(Turkish, CompareOptions.IgnoreCase);

    // Kural: sözleşme manageListProducts; dilim-11 kabul kriteri 6, 7, 8
    public async Task<ProductPageView> ListAsync(Guid brandId, Guid branchId, ProductListFilter filter, string? q, int offset, int take, CancellationToken ct)
    {
        var products = await db.Products.AsNoTracking().Where(p => p.BrandId == brandId).ToListAsync(ct);
        var stocks = await ProductStockLedger.StocksAsync(db, brandId, branchId, null, ct);
        var monthStart = await MonthStartAsync(brandId, branchId, ct);
        var sold = await SoldSinceAsync(brandId, branchId, monthStart, ct);
        int Stock(Product p) => stocks.GetValueOrDefault(p.Id);
        var fragment = q?.Trim().ToLower(Turkish);
        var rows = products
            .Where(p => filter switch
            {
                ProductListFilter.Archived => !p.IsActive,
                ProductListFilter.Low => p.IsActive && Product.StatusFor(Stock(p), p.LowStockThreshold) == ProductStockStatus.Low,
                ProductListFilter.Out => p.IsActive && Product.StatusFor(Stock(p), p.LowStockThreshold) == ProductStockStatus.Out,
                _ => p.IsActive,
            })
            .Where(p => string.IsNullOrEmpty(fragment)
                || p.Name.ToLower(Turkish).Contains(fragment, StringComparison.Ordinal)
                || (p.Barcode?.ToLower(Turkish).Contains(fragment, StringComparison.Ordinal) ?? false))
            .OrderBy(p => p.Name, NameOrder).ThenBy(p => p.Id)
            .Skip(offset).Take(take + 1).ToList();
        var next = rows.Count > take ? PageCursor.Encode(offset + take) : null;
        var items = rows.Take(take).Select(p => Summary(p, Stock(p), sold.GetValueOrDefault(p.Id))).ToList();
        var active = products.Where(p => p.IsActive).ToList();
        var lastCount = await db.StockCounts.AsNoTracking().Where(c => c.BrandId == brandId && c.BranchId == branchId)
            .OrderByDescending(c => c.CountedUtc).Select(c => (Instant?)c.CountedUtc).FirstOrDefaultAsync(ct);
        var summary = new ProductListSummaryView(
            active.Count,
            active.Sum(p => Math.Max(0, Stock(p))),
            sold.Values.Sum(),
            new Money(await SoldAmountSinceAsync(brandId, branchId, monthStart, ct), PlatformDefaults.DefaultCurrency),
            active.Count(p => Product.StatusFor(Stock(p), p.LowStockThreshold) == ProductStockStatus.Low),
            active.Count(p => Product.StatusFor(Stock(p), p.LowStockThreshold) == ProductStockStatus.Out),
            lastCount,
            null);
        return new ProductPageView(items, next, summary);
    }

    // Kural: sözleşme manageGetProduct (son 20 hareket, yeniden eskiye)
    public async Task<ProductDetailView> DetailAsync(Guid brandId, Product product, Guid branchId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(product);
        var stock = (await ProductStockLedger.StocksAsync(db, brandId, branchId, [product.Id], ct)).GetValueOrDefault(product.Id);
        var sold = (await SoldSinceAsync(brandId, branchId, await MonthStartAsync(brandId, branchId, ct), ct)).GetValueOrDefault(product.Id);
        var movements = await db.ProductStockMovements.AsNoTracking()
            .Where(m => m.BrandId == brandId && m.BranchId == branchId && m.ProductId == product.Id)
            .OrderByDescending(m => m.OccurredUtc).ThenByDescending(m => m.Id).Take(MovementCount).ToListAsync(ct);
        var s = Summary(product, stock, sold);
        return new ProductDetailView(
            s.Id, s.Name, s.Manufacturer, s.Barcode, s.Price, s.SaleCommissionPercent, s.LowStockThreshold, s.IsActive, s.StockQuantity,
            s.StockStatus, s.SoldThisMonthQuantity, s.Version, branchId,
            [.. movements.Select(m => new ProductStockMovementView(m.Id, m.Kind.ToString(), m.Delta, m.OccurredUtc, null, m.Note, m.ProductSaleId, false))]);
    }

    private static ProductSummaryView Summary(Product p, int stock, int soldThisMonth) =>
        new(
            p.Id,
            p.Name,
            p.Manufacturer,
            p.Barcode,
            p.Price,
            p.SaleCommissionPercentOverride,
            p.LowStockThreshold,
            p.IsActive,
            stock,
            Product.StatusFor(stock, p.LowStockThreshold).ToString(),
            soldThisMonth,
            ETagVersion.Format(p.Version));

    private async Task<Instant> MonthStartAsync(Guid brandId, Guid branchId, CancellationToken ct)
    {
        var zone = await BranchCalendar.ZoneAsync(tenants, brandId, branchId, ct);
        return clock.GetCurrentInstant().InZone(zone).Date.With(DateAdjusters.StartOfMonth).AtStartOfDayInZone(zone).ToInstant();
    }

    /// <summary>Şubede ayın başından beri satılan tutar: Sold hareketlerinin adedi × satış satırının birim fiyatı (satıştaki fiyat).</summary>
    private Task<long> SoldAmountSinceAsync(Guid brandId, Guid branchId, Instant since, CancellationToken ct) =>
        (from m in db.ProductStockMovements.AsNoTracking()
         join l in db.ProductSaleLines.AsNoTracking() on m.ProductSaleLineId equals l.Id
         where m.BrandId == brandId && m.BranchId == branchId && m.Kind == ProductStockMovementKind.Sold && m.OccurredUtc >= since
         select -m.Delta * l.UnitPriceMinor).SumAsync(ct);

    /// <summary>Şubede ayın başından beri satılan adet (Sold hareketleri).</summary>
    private Task<Dictionary<Guid, int>> SoldSinceAsync(Guid brandId, Guid branchId, Instant since, CancellationToken ct) =>
        db.ProductStockMovements.AsNoTracking()
            .Where(m => m.BrandId == brandId && m.BranchId == branchId && m.Kind == ProductStockMovementKind.Sold && m.OccurredUtc >= since)
            .GroupBy(m => m.ProductId).Select(g => new { g.Key, Sum = -g.Sum(m => m.Delta) })
            .ToDictionaryAsync(x => x.Key, x => x.Sum, ct);
}

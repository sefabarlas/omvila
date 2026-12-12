using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>
/// Elle stok hareketi ve stok sayımı (sözleşme manageRecordStockMovement, manageRecordStockCount; dilim-11 kabul kriteri 2, 8). Aynı ürün ve
/// şubeye yazan işlemler defter kilidiyle sıralı yürür. Stok eksiye düşebilir. Bildirim üretilmez.
/// </summary>
internal sealed class ProductStock(SalesDbContext db, ITenantQueries tenants, IIdGenerator ids, IClock clock)
{
    // Kural: dilim-11 kabul kriteri 2
    public async Task<Result<(Product Product, Guid BranchId)>> RecordMovementAsync(
        Guid brandId, Guid productId, StockMovementRequest body, BranchScope scope, Guid? userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        var product = await db.Products.AsNoTracking().SingleOrDefaultAsync(p => p.Id == productId && p.BrandId == brandId, ct);
        if (product is null)
        {
            return Error.NotFound();
        }

        if (body.BranchId is not { } branchId)
        {
            return Error.Validation("branchId", "required");
        }

        if (!await InScopeAsync(brandId, branchId, scope, ct))
        {
            return Error.NotFound();
        }

        if (body.Quantity is null)
        {
            return Error.Validation("quantity", "required");
        }

        if (!Enum.TryParse<ProductStockMovementKind>(body.Kind, ignoreCase: false, out var kind) || !Enum.IsDefined(kind))
        {
            return Error.Validation("kind", body.Kind is null ? "required" : "invalid_format");
        }

        var movement = ProductStockMovement.Manual(ids, brandId, product.Id, branchId, kind, body.Quantity.Value, body.Note, userId, clock.GetCurrentInstant());
        if (!movement.IsSuccess)
        {
            return movement.Error;
        }

        await ProductStockLedger.LockAsync(db, branchId, [product.Id], ct);
        db.ProductStockMovements.Add(movement.Value);
        await db.SaveChangesAsync(ct);
        return (product, branchId);
    }

    // Kural: dilim-11 kabul kriteri 8 (yalnız farkı olan ürüne Counted; gönderilmeyen ürün değişmez)
    public async Task<Result<StockCountResultView>> RecordCountAsync(
        Guid brandId, StockCountRequest body, BranchScope scope, Guid? userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        if (body.BranchId is not { } branchId)
        {
            return Error.Validation("branchId", "required");
        }

        if (!await InScopeAsync(brandId, branchId, scope, ct))
        {
            return Error.NotFound();
        }

        var lines = body.Lines ?? [];
        if (lines.Any(l => l.ProductId is null || l.CountedQuantity is null))
        {
            return Error.Validation("lines", "required");
        }

        var productIds = lines.Select(l => l.ProductId!.Value).Distinct().ToList();
        var products = await db.Products.AsNoTracking().Where(p => p.BrandId == brandId && p.IsActive && productIds.Contains(p.Id))
            .ToDictionaryAsync(p => p.Id, ct);
        if (products.Count != productIds.Count)
        {
            return Error.NotFound();
        }

        await ProductStockLedger.LockAsync(db, branchId, productIds, ct);
        var stocks = await ProductStockLedger.StocksAsync(db, brandId, branchId, productIds, ct);
        var now = clock.GetCurrentInstant();
        var recorded = StockCount.Record(
            ids, brandId, branchId,
            [.. lines.Select(l => (l.ProductId!.Value, stocks.GetValueOrDefault(l.ProductId!.Value), l.CountedQuantity!.Value))],
            body.Note, userId, now);
        if (!recorded.IsSuccess)
        {
            return recorded.Error;
        }

        var count = recorded.Value;
        db.StockCounts.Add(count);
        foreach (var line in count.Lines.Where(l => l.Delta != 0))
        {
            db.ProductStockMovements.Add(ProductStockMovement.Counted(ids, brandId, line.ProductId, branchId, count.Id, line.Delta, userId, now));
        }

        await db.SaveChangesAsync(ct);
        return new StockCountResultView(
            count.Id, branchId, count.CountedUtc, null,
            [.. count.Lines.Select(l => new StockCountLineView(l.ProductId, products[l.ProductId].Name, l.ExpectedQuantity, l.CountedQuantity, l.Delta))]);
    }

    private async Task<bool> InScopeAsync(Guid brandId, Guid branchId, BranchScope scope, CancellationToken ct) =>
        scope.Includes(branchId) && await tenants.BranchExistsAsync(brandId, branchId, ct);
}

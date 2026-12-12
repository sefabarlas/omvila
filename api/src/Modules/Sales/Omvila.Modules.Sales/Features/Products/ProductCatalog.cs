using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>
/// Ürün tanımı (sözleşme manageCreateProduct, manageUpdateProduct; dilim-11 kabul kriteri 1, 10). Ad aktif ürünler arasında, barkod markada
/// benzersizdir; yazımlar marka kilidiyle sıralanır. Başlangıç stoku o şubeye bir Received hareketidir. Bildirim üretilmez.
/// </summary>
internal sealed class ProductCatalog(SalesDbContext db, ITenantQueries tenants, IIdGenerator ids, IClock clock)
{
    // Kural: dilim-11 kabul kriteri 1; sureler-ve-ayarlar.md § Ürün satışı ve stok
    public async Task<Result<(Product Product, Guid BranchId)>> CreateAsync(
        Guid brandId, ProductCreateRequest body, BranchScope scope, Guid? userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        ArgumentNullException.ThrowIfNull(scope);
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var price = MoneyInput.Read(body.Price, "price", PlatformDefaults.DefaultCurrency, errors);
        if (body.InitialStock is { } initial)
        {
            if (initial.BranchId is null)
            {
                errors["initialStock.branchId"] = ["required"];
            }

            if (initial.Quantity is not (>= 0 and <= PlatformDefaults.ProductMaxMovementQuantity))
            {
                errors["initialStock.quantity"] = ["out_of_range"];
            }
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        var branchId = body.InitialStock?.BranchId ?? await DefaultBranchAsync(brandId, scope, ct);
        if (branchId is not { } branch || !scope.Includes(branch) || !await tenants.BranchExistsAsync(brandId, branch, ct))
        {
            return Error.NotFound();
        }

        var now = clock.GetCurrentInstant();
        var created = Product.Create(ids, brandId, new ProductDraft(
            HasName: true, Name: body.Name, HasManufacturer: true, Manufacturer: body.Manufacturer, HasBarcode: true, Barcode: body.Barcode,
            HasPrice: true, Price: price, HasSaleCommissionPercent: true, SaleCommissionPercent: body.SaleCommissionPercent,
            LowStockThreshold: body.LowStockThreshold), now);
        if (!created.IsSuccess)
        {
            return created.Error;
        }

        var product = created.Value;
        await ProductStockLedger.LockCatalogAsync(db, brandId, ct);
        if (await UniquenessAsync(brandId, product, ct) is { } duplicate)
        {
            return duplicate;
        }

        db.Products.Add(product);
        if (body.InitialStock is { Quantity: > 0 and var quantity })
        {
            db.ProductStockMovements.Add(ProductStockMovement.Manual(
                ids, brandId, product.Id, branch, ProductStockMovementKind.Received, quantity, null, userId, now).Value);
        }

        await db.SaveChangesAsync(ct);
        return (product, branch);
    }

    // Kural: sözleşme manageUpdateProduct; dilim-11 kabul kriteri 10
    public async Task<Result<Product>> UpdateAsync(
        Guid brandId, Guid productId, ProductDraft draft, bool? isActive, uint expectedVersion, CancellationToken ct)
    {
        await ProductStockLedger.LockCatalogAsync(db, brandId, ct);
        var product = await db.Products.SingleOrDefaultAsync(p => p.Id == productId && p.BrandId == brandId, ct);
        if (product is null)
        {
            return Error.NotFound();
        }

        if (!db.MatchesVersion(product, product.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        var updated = product.Update(draft);
        if (!updated.IsSuccess)
        {
            return updated.Error;
        }

        if (isActive is { } active)
        {
            product.SetActive(active);
        }

        if (await UniquenessAsync(brandId, product, ct) is { } duplicate)
        {
            return duplicate;
        }

        await db.SaveChangesAsync(ct);
        return product;
    }

    /// <summary>Ad aktif ürünler arasında (büyük/küçük harf yok sayılır), barkod markanın bütün ürünlerinde benzersiz; değilse 400.</summary>
    private async Task<Error?> UniquenessAsync(Guid brandId, Product product, CancellationToken ct)
    {
        var others = await db.Products.AsNoTracking().Where(p => p.BrandId == brandId && p.Id != product.Id)
            .Select(p => new { p.Name, p.Barcode, p.IsActive }).ToListAsync(ct);
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var key = Product.NameKey(product.Name);
        if (product.IsActive && others.Any(o => o.IsActive && string.Equals(Product.NameKey(o.Name), key, StringComparison.Ordinal)))
        {
            errors["name"] = ["already_exists"];
        }

        if (product.Barcode is { } barcode && others.Any(o => string.Equals(o.Barcode, barcode, StringComparison.Ordinal)))
        {
            errors["barcode"] = ["already_exists"];
        }

        return errors.Count > 0 ? Error.Validation(errors) : null;
    }

    /// <summary>Başlangıç stoku verilmediğinde yanıttaki stokun şubesi: çağıranın kapsamındaki ilk şube.</summary>
    private async Task<Guid?> DefaultBranchAsync(Guid brandId, BranchScope scope, CancellationToken ct) =>
        ((await tenants.GetSummaryAsync(brandId, null, ct))?.Branches ?? []).Select(b => (Guid?)b.Id).FirstOrDefault(b => scope.Includes(b!.Value));
}

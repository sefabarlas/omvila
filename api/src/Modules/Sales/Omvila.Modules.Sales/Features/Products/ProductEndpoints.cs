using System.Security.Claims;
using System.Text.Json;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Idempotency;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>
/// Ürün ve stok uçları (C3, dilim-11): Kasa › Ürünler listesi, ürün ayrıntısı, "Ürün ekle", düzenle ve arşivle, stok hareketi, stok sayımı.
/// Okuma izni payment.collect: sözleşmedeki "payment.collect, stock.manage veya product.manage" bugünkü rol matrisinde aynı rollere
/// (Owner, BranchManager kendi şubesinde) karşılık gelir. Ürün tanımı product.manage, stok stock.manage. Stok branchId şubesi içindir.
/// </summary>
internal static class ProductEndpoints
{
    private const int MaxQueryLength = 60;

    public static void Map(IEndpointRouteBuilder app)
    {
        var products = app.MapApiGroup("/api/v1/manage/products", Audiences.Manage);
        products.MapGet(string.Empty, ListAsync).WithName("manageListProducts").RequirePermission(Permissions.Payment.Collect);
        products.MapPost(string.Empty, CreateAsync).WithName("manageCreateProduct")
            .RequirePermission(Permissions.Product.Manage).RequireIdempotencyKey();
        products.MapGet("/{productId:guid}", GetAsync).WithName("manageGetProduct").RequirePermission(Permissions.Payment.Collect);
        products.MapPatch("/{productId:guid}", UpdateAsync).WithName("manageUpdateProduct")
            .RequirePermission(Permissions.Product.Manage).RequireIfMatch();
        products.MapPost("/{productId:guid}/stock-movements", RecordMovementAsync).WithName("manageRecordStockMovement")
            .RequirePermission(Permissions.Stock.Manage).RequireIdempotencyKey();
        var counts = app.MapApiGroup("/api/v1/manage/stock-counts", Audiences.Manage);
        counts.MapPost(string.Empty, RecordCountAsync).WithName("manageRecordStockCount")
            .RequirePermission(Permissions.Stock.Manage).RequireIdempotencyKey();
    }

    // Kural: sözleşme manageListProducts (filter verilmezse All; summary süzgeçten bağımsız)
    private static async Task<IResult> ListAsync(
        Guid? branchId, string? filter, string? q, int? limit, string? cursor, HttpContext http, ITenantContext tenant, ITenantQueries tenants,
        ProductReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        if (branchId is null)
        {
            return Error.Validation("branchId", "required").ToProblem();
        }

        var parsed = ProductListFilter.All;
        if (filter is not null && (!Enum.TryParse(filter, ignoreCase: false, out parsed) || !Enum.IsDefined(parsed)))
        {
            return Error.Validation("filter", "invalid_format").ToProblem();
        }

        if (q is { Length: > MaxQueryLength })
        {
            return Error.Validation("q", "too_long").ToProblem();
        }

        if (!PageCursor.TryLimit(limit, out var take))
        {
            return Error.Validation("limit", "out_of_range").ToProblem();
        }

        if (!PageCursor.TryDecode(cursor, out var offset))
        {
            return Error.Validation("cursor", "invalid_format").ToProblem();
        }

        if (!await InScopeAsync(http, tenants, brandId, branchId.Value, ct))
        {
            return Error.NotFound().ToProblem();
        }

        return TypedResults.Ok(await reader.ListAsync(brandId, branchId.Value, parsed, q, offset, take, ct));
    }

    private static async Task<IResult> CreateAsync(
        ProductCreateRequest body, HttpContext http, ITenantContext tenant, ProductCatalog catalog, ProductReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var created = await catalog.CreateAsync(brandId, body, BranchScope.From(http.User), UserId(http.User), ct);
        if (!created.IsSuccess)
        {
            return created.Error.ToProblem();
        }

        var (product, branchId) = created.Value;
        http.Response.Headers.ETag = ETagVersion.Format(product.Version);
        return TypedResults.Created($"/api/v1/manage/products/{product.Id}", await reader.DetailAsync(brandId, product, branchId, ct));
    }

    private static async Task<IResult> GetAsync(
        Guid productId, Guid? branchId, HttpContext http, ITenantContext tenant, ITenantQueries tenants, SalesDbContext db, ProductReader reader,
        CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var product = await db.Products.AsNoTracking().SingleOrDefaultAsync(p => p.Id == productId && p.BrandId == brandId, ct);
        if (product is null)
        {
            return Error.NotFound().ToProblem();
        }

        if (branchId is null)
        {
            return Error.Validation("branchId", "required").ToProblem();
        }

        return !await InScopeAsync(http, tenants, brandId, branchId.Value, ct)
            ? Error.NotFound().ToProblem()
            : VersionedResults.Versioned(http, product.Version, await reader.DetailAsync(brandId, product, branchId.Value, ct));
    }

    private static async Task<IResult> UpdateAsync(
        Guid productId, Guid? branchId, JsonElement body, HttpContext http, ITenantContext tenant, ITenantQueries tenants, SalesDbContext db,
        ProductCatalog catalog, ProductReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        if (!await db.Products.AnyAsync(p => p.Id == productId && p.BrandId == brandId, ct))
        {
            return Error.NotFound().ToProblem();
        }

        var (draft, isActive, errors) = ProductPatch.Read(body, PlatformDefaults.DefaultCurrency);
        if (branchId is null)
        {
            errors["branchId"] = ["required"];
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors).ToProblem();
        }

        if (!await InScopeAsync(http, tenants, brandId, branchId!.Value, ct))
        {
            return Error.NotFound().ToProblem();
        }

        var updated = await catalog.UpdateAsync(brandId, productId, draft, isActive, http.GetIfMatchVersion(), ct);
        return updated.IsSuccess
            ? VersionedResults.Versioned(http, updated.Value.Version, await reader.DetailAsync(brandId, updated.Value, branchId.Value, ct))
            : updated.Error.ToProblem();
    }

    private static async Task<IResult> RecordMovementAsync(
        Guid productId, StockMovementRequest body, HttpContext http, ITenantContext tenant, ProductStock stock, ProductReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var recorded = await stock.RecordMovementAsync(brandId, productId, body, BranchScope.From(http.User), UserId(http.User), ct);
        if (!recorded.IsSuccess)
        {
            return recorded.Error.ToProblem();
        }

        var (product, branchId) = recorded.Value;
        return VersionedResults.Versioned(http, product.Version, await reader.DetailAsync(brandId, product, branchId, ct));
    }

    private static async Task<IResult> RecordCountAsync(StockCountRequest body, HttpContext http, ITenantContext tenant, ProductStock stock, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var recorded = await stock.RecordCountAsync(brandId, body, BranchScope.From(http.User), UserId(http.User), ct);
        return recorded.IsSuccess
            ? TypedResults.Created($"/api/v1/manage/stock-counts/{recorded.Value.Id}", recorded.Value)
            : recorded.Error.ToProblem();
    }

    private static async Task<bool> InScopeAsync(HttpContext http, ITenantQueries tenants, Guid brandId, Guid branchId, CancellationToken ct) =>
        BranchScope.From(http.User).Includes(branchId) && await tenants.BranchExistsAsync(brandId, branchId, ct);

    private static Guid? UserId(ClaimsPrincipal user) =>
        Guid.TryParse(user.FindFirst(OmvilaClaims.Subject)?.Value, out var id) ? id : null;
}

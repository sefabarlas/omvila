using System.Security.Claims;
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
using Omvila.Modules.Sales.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>
/// Ürün satışı uçları (C3, dilim-11): "Ürün sat" (randevusuz), satış ayrıntısı ve "Ürün iadesi". İzin payment.collect; ayrıntı ve iade satış
/// şubesinin kapsamında.
/// </summary>
internal static class ProductSaleEndpoints
{
    public static void Map(IEndpointRouteBuilder app)
    {
        var group = app.MapApiGroup("/api/v1/manage/product-sales", Audiences.Manage);
        group.MapPost(string.Empty, SellAsync).WithName("manageSellProducts").RequirePermission(Permissions.Payment.Collect).RequireIdempotencyKey();
        group.MapGet("/{productSaleId:guid}", GetAsync).WithName("manageGetProductSale").RequirePermission(Permissions.Payment.Collect);
        group.MapPost("/{productSaleId:guid}/returns", ReturnAsync).WithName("manageReturnProducts")
            .RequirePermission(Permissions.Payment.Collect).RequireIfMatch();
    }

    private static async Task<IResult> SellAsync(
        ProductSaleRequest body, HttpContext http, ITenantContext tenant, ProductSaleWriter writer, ProductSaleReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var sold = await writer.SellAsync(brandId, body, BranchScope.From(http.User), UserId(http.User), ct);
        if (!sold.IsSuccess)
        {
            return sold.Error.ToProblem();
        }

        http.Response.Headers.ETag = ETagVersion.Format(sold.Value.Version);
        return TypedResults.Created($"/api/v1/manage/product-sales/{sold.Value.Id}", await reader.MapAsync(brandId, sold.Value, ct));
    }

    private static async Task<IResult> GetAsync(
        Guid productSaleId, HttpContext http, ITenantContext tenant, SalesDbContext db, ProductSaleReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var sale = await db.ProductSales.AsNoTracking().Include(s => s.Lines).Include(s => s.Returns).ThenInclude(r => r.Lines)
            .SingleOrDefaultAsync(s => s.Id == productSaleId && s.BrandId == brandId, ct);
        return sale is null || !BranchScope.From(http.User).Includes(sale.BranchId)
            ? Error.NotFound().ToProblem()
            : VersionedResults.Versioned(http, sale.Version, await reader.MapAsync(brandId, sale, ct));
    }

    private static async Task<IResult> ReturnAsync(
        Guid productSaleId, ProductReturnRequest body, HttpContext http, ITenantContext tenant, ProductSaleWriter writer, ProductSaleReader reader,
        CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var returned = await writer.ReturnAsync(brandId, productSaleId, body, BranchScope.From(http.User), http.GetIfMatchVersion(), UserId(http.User), ct);
        return returned.IsSuccess
            ? VersionedResults.Versioned(http, returned.Value.Version, await reader.MapAsync(brandId, returned.Value, ct))
            : returned.Error.ToProblem();
    }

    private static Guid? UserId(ClaimsPrincipal user) =>
        Guid.TryParse(user.FindFirst(OmvilaClaims.Subject)?.Value, out var id) ? id : null;
}

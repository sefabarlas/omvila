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
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>
/// Hediye çeki uçları (C4, dilim-09): Kasa › Hediye çekleri listesi, "Hediye çeki sat", ayrıntı, kasada kodla arama ve "Çeki iptal et".
/// İzin payment.collect; liste, ayrıntı ve iptal satış şubesinin kapsamında, kodla arama markanın bütün şubelerinde.
/// </summary>
internal static class GiftVoucherEndpoints
{
    private const int MaxQueryLength = 20;

    public static void Map(IEndpointRouteBuilder app)
    {
        var group = app.MapApiGroup("/api/v1/manage/gift-vouchers", Audiences.Manage);
        group.MapGet(string.Empty, ListAsync).WithName("manageListGiftVouchers").RequirePermission(Permissions.Payment.Collect);
        group.MapPost(string.Empty, SellAsync).WithName("manageSellGiftVoucher")
            .RequirePermission(Permissions.Payment.Collect).RequireIdempotencyKey();
        group.MapGet("/lookup", LookupAsync).WithName("manageLookupGiftVoucher").RequirePermission(Permissions.Payment.Collect);
        group.MapGet("/{giftVoucherId:guid}", GetAsync).WithName("manageGetGiftVoucher").RequirePermission(Permissions.Payment.Collect);
        group.MapPost("/{giftVoucherId:guid}/cancel", CancelAsync).WithName("manageCancelGiftVoucher")
            .RequirePermission(Permissions.Payment.Collect).RequireIfMatch();
    }

    // Kural: sözleşme manageListGiftVouchers (en yeni satış önde; status verilmezse Active; summary süzgeçten bağımsız)
    private static async Task<IResult> ListAsync(
        string? status, string? q, int? limit, string? cursor, HttpContext http, ITenantContext tenant, GiftVoucherReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        GiftVoucherStatus? parsed = null;
        if (status is not null and not "All")
        {
            if (!Enum.TryParse<GiftVoucherStatus>(status, ignoreCase: false, out var s) || !Enum.IsDefined(s))
            {
                return Error.Validation("status", "invalid_format").ToProblem();
            }

            parsed = s;
        }
        else if (status is null)
        {
            parsed = GiftVoucherStatus.Active;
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

        var scope = BranchScope.From(http.User);
        var query = reader.Scoped(brandId, scope);
        if (parsed is { } only)
        {
            query = query.Where(v => v.Status == only);
        }

        if (!string.IsNullOrWhiteSpace(q))
        {
            var fragment = GiftVoucherCode.Fragment(q);
            query = query.Where(v => v.Code.Contains(fragment));
        }

        var rows = await query.Include(v => v.Redemptions).OrderByDescending(v => v.SoldUtc).ThenByDescending(v => v.Id)
            .Skip(offset).Take(take + 1).ToListAsync(ct);
        var next = rows.Count > take ? PageCursor.Encode(offset + take) : null;
        var items = await reader.MapSummariesAsync(brandId, [.. rows.Take(take)], ct);
        return TypedResults.Ok(new GiftVoucherPageView(items, next, await reader.SummarizeAsync(brandId, scope, ct)));
    }

    private static async Task<IResult> SellAsync(
        GiftVoucherSaleRequest body, HttpContext http, ITenantContext tenant, GiftVoucherSales sales, GiftVoucherReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var sold = await sales.SellAsync(brandId, body, BranchScope.From(http.User), UserId(http.User), ct);
        if (!sold.IsSuccess)
        {
            return sold.Error.ToProblem();
        }

        var voucher = sold.Value;
        http.Response.Headers.ETag = ETagVersion.Format(voucher.Version);
        return TypedResults.Created($"/api/v1/manage/gift-vouchers/{voucher.Id}", await reader.MapDetailAsync(brandId, voucher, ct));
    }

    // Kural: sözleşme manageLookupGiftVoucher (şube kapsamından bağımsız; her durumdaki çek döner; bilinmeyen kod 404)
    private static async Task<IResult> LookupAsync(string? code, ITenantContext tenant, SalesDbContext db, GiftVoucherReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        if (string.IsNullOrWhiteSpace(code))
        {
            return Error.Validation("code", "required").ToProblem();
        }

        if (code.Length > MaxQueryLength)
        {
            return Error.Validation("code", "too_long").ToProblem();
        }

        var normalized = GiftVoucherCode.Normalize(code);
        var voucher = normalized is null
            ? null
            : await db.GiftVouchers.AsNoTracking().Include(v => v.Redemptions).SingleOrDefaultAsync(v => v.BrandId == brandId && v.Code == normalized, ct);
        return voucher is null
            ? Error.NotFound().ToProblem()
            : TypedResults.Ok((await reader.MapSummariesAsync(brandId, [voucher], ct))[0]);
    }

    private static async Task<IResult> GetAsync(
        Guid giftVoucherId, HttpContext http, ITenantContext tenant, GiftVoucherReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var voucher = await reader.Scoped(brandId, BranchScope.From(http.User)).Include(v => v.Redemptions)
            .SingleOrDefaultAsync(v => v.Id == giftVoucherId, ct);
        return voucher is null
            ? Error.NotFound().ToProblem()
            : VersionedResults.Versioned(http, voucher.Version, await reader.MapDetailAsync(brandId, voucher, ct));
    }

    private static async Task<IResult> CancelAsync(
        Guid giftVoucherId, GiftVoucherCancelRequest body, HttpContext http, ITenantContext tenant, GiftVoucherSales sales, GiftVoucherReader reader,
        CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var cancelled = await sales.CancelAsync(brandId, giftVoucherId, body, BranchScope.From(http.User), http.GetIfMatchVersion(), UserId(http.User), ct);
        if (!cancelled.IsSuccess)
        {
            return cancelled.Error.ToProblem();
        }

        var voucher = cancelled.Value;
        return VersionedResults.Versioned(http, voucher.Version, await reader.MapDetailAsync(brandId, voucher, ct));
    }

    private static Guid? UserId(ClaimsPrincipal user) =>
        Guid.TryParse(user.FindFirst(OmvilaClaims.Subject)?.Value, out var id) ? id : null;
}

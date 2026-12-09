using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Idempotency;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Loyalty;

/// <summary>
/// Müşteri kartı sadakat bloğu ve "Damgayı düzelt" (sözleşme manageGetCustomerLoyaltyCard, manageAdjustCustomerLoyaltyCard; dilim-08).
/// Düzeltme müşteriye bildirim üretmez; kullanıcı, saat ve neden defter satırında saklanır.
/// </summary>
internal static class CustomerLoyaltyCardEndpoints
{
    public static void Map(IEndpointRouteBuilder app)
    {
        var group = app.MapApiGroup("/api/v1/manage/customers", Audiences.Manage);
        group.MapGet("/{brandCustomerId:guid}/loyalty-card", GetAsync).WithName("manageGetCustomerLoyaltyCard")
            .RequirePermission(Permissions.Customer.View);
        group.MapPost("/{brandCustomerId:guid}/loyalty-card/adjustments", AdjustAsync).WithName("manageAdjustCustomerLoyaltyCard")
            .RequirePermission(Permissions.Loyalty.Adjust).RequireIdempotencyKey();
    }

    private static async Task<IResult> GetAsync(
        Guid brandCustomerId, ITenantContext tenant, ICustomerDirectory customers, LoyaltyCardReader reader, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        if ((await customers.GetDisplayInfoAsync(brandId, [brandCustomerId], ct)).Count == 0)
        {
            return Error.NotFound().ToProblem();
        }

        return TypedResults.Ok(await reader.ReadAsync(brandId, brandCustomerId, ct));
    }

    // Kural: sözleşme manageAdjustCustomerLoyaltyCard; dilim-08 kabul kriteri 8
    private static async Task<IResult> AdjustAsync(
        Guid brandCustomerId, LoyaltyAdjustmentWriteRequest body, HttpContext http, ITenantContext tenant, SalesDbContext db,
        ICustomerDirectory customers, ITenantQueries tenants, LoyaltyCardReader reader, IIdGenerator ids, IClock clock, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        var brandId = tenant.RequireBrandId();
        if ((await customers.GetDisplayInfoAsync(brandId, [brandCustomerId], ct)).Count == 0)
        {
            return Error.NotFound().ToProblem();
        }

        var program = await db.LoyaltyPrograms.AsNoTracking().SingleOrDefaultAsync(p => p.BrandId == brandId, ct);
        if (program is not { IsEnabled: true })
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition).ToProblem();
        }

        await LoyaltyLedger.LockCardAsync(db, brandCustomerId, ct);
        var balance = await LoyaltyLedger.BalanceAsync(db, brandId, brandCustomerId, ct);
        var errors = Validate(body, program.StampTarget, balance);
        if (errors.Count > 0)
        {
            return Error.Validation(errors).ToProblem();
        }

        var add = string.Equals(body.Direction, LoyaltyAdjustmentWriteRequest.Add, StringComparison.Ordinal);
        var delta = add ? body.Count!.Value : -body.Count!.Value;
        var now = clock.GetCurrentInstant();
        db.LoyaltyStampEntries.Add(LoyaltyStampEntry.Adjust(ids, brandId, brandCustomerId, delta, body.Reason!, AuditActor.From(http).UserId, now));
        if (add)
        {
            var today = now.InZone(await BranchCalendar.ZoneAsync(tenants, brandId, null, ct)).Date;
            LoyaltyLedger.Settle(db, ids, program, brandCustomerId, balance + delta, today, now);
        }

        await db.SaveChangesAsync(ct);
        return TypedResults.Ok(await reader.ReadAsync(brandId, brandCustomerId, ct));
    }

    private static Dictionary<string, string[]> Validate(LoyaltyAdjustmentWriteRequest body, int stampTarget, int balance)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var remove = string.Equals(body.Direction, LoyaltyAdjustmentWriteRequest.Remove, StringComparison.Ordinal);
        if (!remove && !string.Equals(body.Direction, LoyaltyAdjustmentWriteRequest.Add, StringComparison.Ordinal))
        {
            errors["direction"] = ["required"];
        }

        if (body.Count is not { } count)
        {
            errors["count"] = ["required"];
        }
        else if (count < 1 || count > stampTarget || (remove && count > balance))
        {
            errors["count"] = ["out_of_range"];
        }

        var reason = body.Reason?.Trim();
        if (string.IsNullOrEmpty(reason))
        {
            errors["reason"] = ["required"];
        }
        else if (reason.Length > LoyaltyStampEntry.ReasonMaxLength)
        {
            errors["reason"] = ["out_of_range"];
        }

        return errors;
    }
}

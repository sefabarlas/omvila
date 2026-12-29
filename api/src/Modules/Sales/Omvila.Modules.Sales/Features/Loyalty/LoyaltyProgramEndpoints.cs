using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Catalog.Contracts;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Loyalty;

/// <summary>
/// Sadakat kartı kuralı (sözleşme manageGetLoyaltyProgram, manageUpdateLoyaltyProgram; AyarlarSadakat; dilim-08). Kural hiç
/// kaydedilmediyse GET varsayılanlarla ve ETag W/"0" ile döner, ilk PUT bu sürümle gönderilir. İzin: settings.manage (Owner).
/// </summary>
internal static class LoyaltyProgramEndpoints
{
    private const uint MissingVersion = 0;

    public static void Map(IEndpointRouteBuilder app)
    {
        var group = app.MapApiGroup("/api/v1/manage/brand/loyalty-program", Audiences.Manage);
        group.MapGet(string.Empty, GetAsync).WithName("manageGetLoyaltyProgram").RequirePermission(Permissions.Settings.Manage);
        group.MapPut(string.Empty, UpdateAsync).WithName("manageUpdateLoyaltyProgram")
            .RequirePermission(Permissions.Settings.Manage).RequireIfMatch();
    }

    private static async Task<IResult> GetAsync(HttpContext http, ITenantContext tenant, SalesDbContext db, IServiceDirectory services, CancellationToken ct)
    {
        var brandId = tenant.RequireBrandId();
        var program = await db.LoyaltyPrograms.AsNoTracking().SingleOrDefaultAsync(p => p.BrandId == brandId, ct);
        return program is null
            ? VersionedResults.Versioned(http, MissingVersion, LoyaltyProgramView.Missing(MissingVersion))
            : VersionedResults.Versioned(http, program.Version, await ViewAsync(program, brandId, services, ct));
    }

    // Kural: sözleşme manageUpdateLoyaltyProgram; dilim-08 kabul kriteri 1
    private static async Task<IResult> UpdateAsync(
        LoyaltyProgramWriteRequest body, HttpContext http, ITenantContext tenant, SalesDbContext db, IServiceDirectory services,
        ITenantQueries tenants, IIdGenerator ids, IClock clock, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        var brandId = tenant.RequireBrandId();
        var program = await db.LoyaltyPrograms.SingleOrDefaultAsync(p => p.BrandId == brandId, ct);
        var expected = http.GetIfMatchVersion();
        if (program is null ? expected != MissingVersion : !db.MatchesVersion(program, program.Version, expected))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var requested = (body.EligibleServiceIds ?? []).Append(body.RewardServiceId ?? Guid.Empty).Where(id => id != Guid.Empty).Distinct().ToList();
        var summaries = await services.GetSummariesAsync(brandId, requested, ct);
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var active = summaries.Values.Where(s => s.IsActive).Select(s => s.ServiceId).ToHashSet();
        var kept = (program?.EligibleServiceIds ?? []).Append(program?.RewardServiceId ?? Guid.Empty).ToHashSet();
        var draft = body.ToDraft(active, kept, errors);
        if (draft is null)
        {
            return Error.Validation(errors).ToProblem();
        }

        var now = clock.GetCurrentInstant();
        var userId = AuditActor.From(http).UserId;
        if (program is null)
        {
            program = LoyaltyProgram.Create(ids, brandId, draft, userId, now);
            db.LoyaltyPrograms.Add(program);
        }
        else
        {
            program.Update(draft, userId, now);
        }

        await db.SaveChangesAsync(ct);
        var today = now.InZone(await BranchCalendar.ZoneAsync(tenants, brandId, null, ct)).Date;
        if (await LoyaltyLedger.SettleAllAsync(db, ids, program, today, now, ct) > 0)
        {
            await db.SaveChangesAsync(ct);
        }

        return VersionedResults.Versioned(http, program.Version, await ViewAsync(program, brandId, services, ct));
    }

    private static async Task<LoyaltyProgramView> ViewAsync(LoyaltyProgram program, Guid brandId, IServiceDirectory services, CancellationToken ct)
    {
        string? name = null;
        if (program.RewardServiceId is { } id)
        {
            name = (await services.GetSummariesAsync(brandId, [id], ct)).GetValueOrDefault(id)?.Name;
        }

        return LoyaltyProgramView.From(program, name);
    }
}

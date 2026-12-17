using System.Globalization;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Tenancy.Domain;
using Omvila.Modules.Tenancy.Infrastructure;
using Omvila.SharedKernel;
using static Omvila.Modules.Tenancy.Features.ManageEndpointSupport;

namespace Omvila.Modules.Tenancy.Features.Branches;

/// <summary>
/// Şubenin haftalık saatleri (kabul kriteri 5). Kayıt bütün haftayı değiştirir. Sürüm şube satırının sürümüdür:
/// saat kaydı şubenin sürümünü de ilerletir (T-29).
/// </summary>
internal static class WorkingHoursEndpoints
{
    public static void Map(RouteGroupBuilder branches)
    {
        branches.MapGet("/{branchId:guid}/working-hours", GetAsync).WithName("manageGetBranchWorkingHours").RequireAuthenticated(Audiences.Manage);
        branches.MapPut("/{branchId:guid}/working-hours", SetAsync).WithName("manageSetBranchWorkingHours")
            .RequirePermission(Permissions.Settings.Manage).RequireIfMatch();
    }

    private static async Task<IResult> GetAsync(Guid branchId, HttpContext http, ITenantContext tenant, TenancyDbContext db, CancellationToken ct)
    {
        var branch = await BranchEndpoints.FindAsync(db, tenant, http.User, branchId, track: false, ct);
        if (branch is null)
        {
            return Error.NotFound().ToProblem();
        }

        var rows = await db.BranchHours.AsNoTracking().Where(h => h.BranchId == branchId).ToListAsync(ct);
        return Versioned(http, branch.Version, ToDto(rows, branch.Version));
    }

    private static async Task<IResult> SetAsync(
        Guid branchId, WeeklyHoursDto body, HttpContext http, ITenantContext tenant, TenancyDbContext db, IIdGenerator ids, CancellationToken ct)
    {
        var branch = await BranchEndpoints.FindAsync(db, tenant, http.User, branchId, track: true, ct);
        if (branch is null)
        {
            return Error.NotFound().ToProblem();
        }

        if (!Matches(db, branch, branch.Version, http.GetIfMatchVersion()))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var hours = WeeklyHoursInput.Parse(body);
        if (!hours.IsSuccess)
        {
            return hours.Error.ToProblem();
        }

        var firstHours = !await db.BranchHours.AnyAsync(h => h.BranchId == branchId, ct);
        await db.BranchHours.Where(h => h.BranchId == branchId).ExecuteDeleteAsync(ct);
        var branchRows = BranchWorkingHours.From(branch.BrandId, branchId, hours.Value.Hours, ids.New).ToList();
        db.BranchHours.AddRange(branchRows);
        if (firstHours)
        {
            await CopyToOwnerWithoutHoursAsync(db, ids, branchId, branchRows, ct);
        }

        db.Entry(branch).State = EntityState.Modified;
        await db.SaveChangesAsync(ct);

        var rows = await db.BranchHours.AsNoTracking().Where(h => h.BranchId == branchId).ToListAsync(ct);
        return Versioned(http, branch.Version, ToDto(rows, branch.Version));
    }

    // Kayıt şubeyi ve sahip personelini saatsiz kurar (TenantProvisioning); personel eklemedeki "İşletme saatleriyle
    // aynı" varsayılanı sahibe burada uygulanır: şubenin ilk saatleri, birincil şubesi bu olan ve hiçbir şubede saati
    // olmayan sahibe kopyalanır. Sonraki kayıtlar kopyalamaz (bağ tutulmaz, dilim-01 § Alan kuralları). Saatsiz sahip
    // müsaitlik motorunda (musaitlik.md § 2 adım 2) hep dolu görünür.
    private static async Task CopyToOwnerWithoutHoursAsync(
        TenancyDbContext db, IIdGenerator ids, Guid branchId, IReadOnlyList<BranchWorkingHours> rows, CancellationToken ct)
    {
        var links = await (
            from link in db.StaffBranches
            join staff in db.Staff on link.StaffId equals staff.Id
            where link.BranchId == branchId && link.IsPrimary && link.IsActive && staff.IsActive && staff.UserId != null
                && !db.StaffBranches.Any(other => other.StaffId == staff.Id && db.StaffHours.Any(h => h.StaffBranchId == other.Id))
            select link).AsNoTracking().ToListAsync(ct);
        foreach (var link in links)
        {
            db.StaffHours.AddRange(rows.Select(h => StaffWorkingHours.Create(ids.New(), link.BrandId, link.Id, h.DayOfWeek, h.StartTime, h.EndTime)));
        }
    }

    private static WeeklyHoursDto ToDto(IEnumerable<BranchWorkingHours> rows, uint version) => new(
        [.. rows.GroupBy(r => r.DayOfWeek).OrderBy(g => g.Key).Select(g => new WeeklyHoursDayDto(
            (int)g.Key,
            [.. g.OrderBy(r => r.StartTime).Select(r => new TimeIntervalDto(TimeText.Format(r.StartTime), TimeText.Format(r.EndTime)))]))],
        version.ToString(CultureInfo.InvariantCulture));
}

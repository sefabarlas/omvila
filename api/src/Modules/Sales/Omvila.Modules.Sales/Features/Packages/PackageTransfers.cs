using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Packages;

/// <summary>
/// Müşteri kartı Paketler satır menüsü (T-164): "Seans geri ver" (Gelmedi'de yanan seans; S-09) ve "Paketi devret"
/// (manageRestorePackageSession, manageTransferCustomerPackage). İkisi de para kaydetmez; kim ve ne zaman denetim kaydına yazılır.
/// </summary>
internal sealed class PackageTransfers(
    SalesDbContext db, ICustomerDirectory customers, ITenantQueries tenants, IAppointmentQueries appointments, IAuditLog audit,
    IIdGenerator ids, IClock clock)
{
    // Kural: S-09 ("salon elle geri verebilir"); sözleşme manageRestorePackageSession
    public async Task<Result<CustomerPackage>> RestoreAsync(
        Guid brandId, Guid customerPackageId, Guid usageId, PackageScope scope, uint expectedVersion, AuditActor actor, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(scope);
        ArgumentNullException.ThrowIfNull(actor);
        var package = await LockAsync(brandId, customerPackageId, ct);
        if (package is null || !scope.Covers(package))
        {
            return Error.NotFound();
        }

        var itemIds = package.Items.Select(i => i.Id).ToList();
        var usage = await db.PackageSessionUsages.SingleOrDefaultAsync(u => u.Id == usageId && u.BrandId == brandId && itemIds.Contains(u.CustomerPackageItemId), ct);
        if (usage is null)
        {
            return Error.NotFound();
        }

        if (!db.MatchesVersion(package, package.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        var context = (await appointments.GetPackageUsageContextsAsync(brandId, [usage.AppointmentItemId], ct)).GetValueOrDefault(usage.AppointmentItemId);
        if (package.Status != CustomerPackageStatus.Active || context is not { IsNoShow: true })
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        var restored = usage.Restore(actor.UserId, clock.GetCurrentInstant());
        if (!restored.IsSuccess)
        {
            return restored.Error;
        }

        // Sürüm (ETag) paket satırındadır: defter değişince paket de değişmiş sayılır.
        db.Entry(package).State = EntityState.Modified;
        await audit.WriteAsync(actor.Entry(brandId, AuditAction.Update, nameof(CustomerPackage), package.Id, new Dictionary<string, object?>(StringComparer.Ordinal)
        {
            ["operation"] = "restore_session",
            ["usageId"] = usage.Id,
            ["appointmentId"] = usage.AppointmentId,
        }), ct);
        await db.SaveChangesAsync(ct);
        return package;
    }

    // Kural: durum-makinesi.md § 5 (Active → Transferred); sözleşme manageTransferCustomerPackage
    public async Task<Result<CustomerPackage>> TransferAsync(
        Guid brandId, Guid customerPackageId, PackageTransferRequest body, PackageScope scope, uint expectedVersion, AuditActor actor, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        ArgumentNullException.ThrowIfNull(scope);
        ArgumentNullException.ThrowIfNull(actor);
        var package = await LockAsync(brandId, customerPackageId, ct);
        if (package is null || !scope.Covers(package))
        {
            return Error.NotFound();
        }

        if (!db.MatchesVersion(package, package.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        if (body.ToBrandCustomerId is not { } targetId)
        {
            return Error.Validation("toBrandCustomerId", "required");
        }

        if (targetId == package.BrandCustomerId || (await customers.GetDisplayInfoAsync(brandId, [targetId], ct)).Count == 0)
        {
            return Error.Validation("toBrandCustomerId", "out_of_range");
        }

        var itemIds = package.Items.Select(i => i.Id).ToList();
        var used = await db.PackageSessionUsages.AsNoTracking()
            .Where(u => itemIds.Contains(u.CustomerPackageItemId) && u.RevertedUtc == null)
            .GroupBy(u => u.CustomerPackageItemId)
            .Select(g => new { g.Key, Count = g.Count() })
            .ToDictionaryAsync(x => x.Key, x => x.Count, ct);
        var remaining = package.Items.ToDictionary(i => i.Id, i => i.Remaining(used.GetValueOrDefault(i.Id)));
        var now = clock.GetCurrentInstant();
        var today = now.InZone(await BranchCalendar.ZoneAsync(tenants, brandId, package.BranchId, ct)).Date;
        var transferred = package.Transfer(ids, targetId, remaining, today, actor.UserId, now);
        if (!transferred.IsSuccess)
        {
            return transferred.Error;
        }

        db.CustomerPackages.Add(transferred.Value);
        await audit.WriteAsync(actor.Entry(brandId, AuditAction.Update, nameof(CustomerPackage), package.Id, new Dictionary<string, object?>(StringComparer.Ordinal)
        {
            ["operation"] = "transfer",
            ["toBrandCustomerId"] = targetId,
            ["toCustomerPackageId"] = transferred.Value.Id,
            ["sessions"] = transferred.Value.TransferredSessionCount,
        }), ct);
        await db.SaveChangesAsync(ct);
        return package;
    }

    /// <summary>Müşteri paketi satırını kilitler (seans ayırma ile sıraya girer; PackageSessions gibi) ve kalemlerini yükler.</summary>
    private async Task<CustomerPackage?> LockAsync(Guid brandId, Guid customerPackageId, CancellationToken ct)
    {
        var package = (await db.CustomerPackages
            .FromSql($"SELECT *, xmin FROM sales.customer_packages WHERE id = {customerPackageId} AND brand_id = {brandId} FOR UPDATE")
            .ToListAsync(ct)).SingleOrDefault();
        if (package is not null)
        {
            await db.Entry(package).Collection(p => p.Items).LoadAsync(ct);
        }

        return package;
    }
}

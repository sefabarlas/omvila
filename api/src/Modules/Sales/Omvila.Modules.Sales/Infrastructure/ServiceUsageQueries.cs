using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary><see cref="IServiceUsageQueries"/>. Kalan seans defterden hesaplanır; süresi geçmiş paket ve hak sayılmaz.</summary>
internal sealed class ServiceUsageQueries(SalesDbContext db, ITenantQueries tenants, IClock clock) : IServiceUsageQueries
{
    // Kural: alan-modeli.md § Service "Pasifleştirme" (B8)
    public async Task<ServiceUsage> GetAsync(Guid brandId, Guid serviceId, CancellationToken ct)
    {
        var today = clock.GetCurrentInstant().InZone(await BranchCalendar.ZoneAsync(tenants, brandId, null, ct)).Date;

        var packageNames = await db.Packages.AsNoTracking()
            .Where(p => p.BrandId == brandId && p.IsActive && p.Items.Any(i => i.ServiceId == serviceId))
            .OrderBy(p => p.Name)
            .Select(p => p.Name)
            .ToListAsync(ct);

        var items = await (from package in db.CustomerPackages.AsNoTracking()
                           from item in package.Items
                           where package.BrandId == brandId && package.Status == CustomerPackageStatus.Active && package.ExpiresOn >= today
                                 && item.ServiceId == serviceId
                           select new
                           {
                               package.BrandCustomerId,
                               Item = item,
                               Used = db.PackageSessionUsages.Count(u => u.CustomerPackageItemId == item.Id && u.RevertedUtc == null),
                           })
            .ToListAsync(ct);
        var remaining = items.Select(x => (x.BrandCustomerId, Sessions: x.Item.Remaining(x.Used))).Where(x => x.Sessions > 0).ToList();

        var program = await db.LoyaltyPrograms.AsNoTracking().SingleOrDefaultAsync(p => p.BrandId == brandId && p.IsEnabled, ct);
        var unusedRewards = program is null
            ? 0
            : await db.LoyaltyRewards.CountAsync(
                r => r.BrandId == brandId && r.ServiceId == serviceId && r.Status == LoyaltyRewardStatus.Available
                     && (r.ExpiresOn == null || r.ExpiresOn >= today),
                ct);

        return new ServiceUsage(
            packageNames,
            remaining.Sum(x => x.Sessions),
            remaining.Select(x => x.BrandCustomerId).Distinct().Count(),
            program?.RewardServiceId == serviceId,
            unusedRewards);
    }
}

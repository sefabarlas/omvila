using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary>
/// <see cref="ICustomerPackageBadges"/>: müşteri uygulaması rozetinde müşterinin kartları birden çok markada olduğundan okuma
/// platform bağlamında, yalnız verilen kart kimlikleriyle süzülerek yapılır (ADR-0006 § sistem süreçleri); panelin "Paketli"
/// sorgusu çağıranın kiracı bağlamındadır. Kalan seans defterden.
/// </summary>
internal sealed class CustomerPackageBadges(SalesDbContext db, IDbSession session) : ICustomerPackageBadges
{
    public async Task<IReadOnlyDictionary<Guid, IReadOnlyList<PackageBadge>>> ListActiveAsync(
        IReadOnlyCollection<Guid> brandCustomerIds, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(brandCustomerIds);
        if (brandCustomerIds.Count == 0)
        {
            return new Dictionary<Guid, IReadOnlyList<PackageBadge>>();
        }

        var previous = session.Scope;
        await session.SetTenantAsync(TenantScope.Platform, ct);
        try
        {
            var remaining = await RemainingAsync(
                db.CustomerPackages.Where(p => brandCustomerIds.Contains(p.BrandCustomerId)), ct);

            // Kural: sözleşme meListBrands.activePackages (Active ve kalan seansı olan)
            return remaining
                .Where(x => x.Remaining > 0)
                .GroupBy(x => x.Package.BrandCustomerId)
                .ToDictionary(
                    g => g.Key,
                    g => (IReadOnlyList<PackageBadge>)[.. g.OrderBy(x => x.Package.ExpiresOn).ThenBy(x => x.Package.Id)
                        .Select(x => new PackageBadge(x.Package.Id, x.Package.PackageNameSnapshot, x.Remaining))]);
        }
        finally
        {
            await session.SetTenantAsync(previous, ct);
        }
    }

    public async Task<IReadOnlySet<Guid>> ListCustomersWithActivePackageAsync(
        Guid brandId, IReadOnlyCollection<Guid>? brandCustomerIds, CancellationToken ct)
    {
        if (brandCustomerIds is { Count: 0 })
        {
            return new HashSet<Guid>();
        }

        var query = db.CustomerPackages.Where(p => p.BrandId == brandId);
        if (brandCustomerIds is not null)
        {
            query = query.Where(p => brandCustomerIds.Contains(p.BrandCustomerId));
        }

        // Kural: alan-modeli.md § Tag "Paketli" = Active ve kalan seansı olan paket (meListBrands.activePackages ile aynı)
        var remaining = await RemainingAsync(query, ct);
        return remaining.Where(x => x.Remaining > 0).Select(x => x.Package.BrandCustomerId).ToHashSet();
    }

    // Active paketler ve kalan seansları (defterden: geri dönmemiş kullanımlar düşülür).
    private async Task<List<(CustomerPackage Package, int Remaining)>> RemainingAsync(IQueryable<CustomerPackage> query, CancellationToken ct)
    {
        var packages = await query.AsNoTracking()
            .Include(p => p.Items)
            .Where(p => p.Status == CustomerPackageStatus.Active)
            .ToListAsync(ct);
        var itemIds = packages.SelectMany(p => p.Items).Select(i => i.Id).ToList();
        var used = itemIds.Count == 0
            ? []
            : await db.PackageSessionUsages.AsNoTracking()
                .Where(u => itemIds.Contains(u.CustomerPackageItemId) && u.RevertedUtc == null)
                .GroupBy(u => u.CustomerPackageItemId)
                .Select(g => new { g.Key, Count = g.Count() })
                .ToDictionaryAsync(x => x.Key, x => x.Count, ct);
        return [.. packages.Select(p => (p, p.Items.Sum(i => i.Remaining(used.GetValueOrDefault(i.Id)))))];
    }
}

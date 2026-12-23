using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Catalog.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Catalog.Infrastructure;

/// <summary><see cref="IPlatformCatalogStats"/>: platform okuma servisi (ADR-0006); başka bağlamda çağrı programlama hatasıdır.</summary>
internal sealed class PlatformCatalogStats(CatalogDbContext db, ITenantContext tenant) : IPlatformCatalogStats
{
    public async Task<IReadOnlySet<Guid>> GetBrandsWithServicesAsync(IReadOnlyCollection<Guid> brandIds, CancellationToken ct)
    {
        RequirePlatformScope();
        return (await db.Services.AsNoTracking()
                .Where(s => brandIds.Contains(s.BrandId) && s.IsActive)
                .Select(s => s.BrandId)
                .Distinct()
                .ToListAsync(ct))
            .ToHashSet();
    }

    public Task<Instant?> GetFirstServiceUtcAsync(Guid brandId, CancellationToken ct)
    {
        RequirePlatformScope();
        return db.Services.AsNoTracking().Where(s => s.BrandId == brandId).MinAsync(s => (Instant?)s.CreatedUtc, ct);
    }

    private void RequirePlatformScope()
    {
        if (!tenant.Scope.IsPlatform)
        {
            throw new DomainException("Platform okuma servisi yalnız platform bağlamında çağrılır (ADR-0006).");
        }
    }
}

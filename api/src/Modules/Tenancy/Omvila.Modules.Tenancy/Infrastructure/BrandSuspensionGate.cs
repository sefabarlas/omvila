using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Tenancy.Domain;

namespace Omvila.Modules.Tenancy.Infrastructure;

/// <summary><see cref="IBrandSuspensionGate"/>: markanın durumu birincil anahtarla okunur.</summary>
internal sealed class BrandSuspensionGate(TenancyDbContext db) : IBrandSuspensionGate
{
    public Task<bool> IsSuspendedAsync(Guid brandId, CancellationToken ct) =>
        db.Brands.AnyAsync(b => b.Id == brandId && b.Status == BrandStatus.Suspended, ct);
}

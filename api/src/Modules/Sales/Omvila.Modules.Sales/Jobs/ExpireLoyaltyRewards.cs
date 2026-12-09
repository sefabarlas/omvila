using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Sales.Jobs;

/// <summary>
/// ExpireLoyaltyRewards (sureler-ve-ayarlar.md § Sadakat kartı; dilim-08 kabul kriteri 10): son kullanım günü markanın yerel
/// takviminde geçen <c>Available</c> hak <c>Expired</c> olur (idempotent). Adaylar platform kapsamında UTC gününe göre geniş bulunur,
/// her marka kendi kiracı bağlamında saat dilimiyle kesinleştirilir. Kural kapalıyken de işler (dilim-08 § Varsayımlar 3).
/// </summary>
internal sealed partial class ExpireLoyaltyRewards(
    SalesDbContext db,
    IDbSession session,
    ITenantQueries tenants,
    IClock clock,
    ILogger<ExpireLoyaltyRewards> logger) : IPeriodicJob
{
    public string Key => "ExpireLoyaltyRewards";

    public async Task RunAsync(CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var utcToday = now.InUtc().Date;
        var brandIds = await db.LoyaltyRewards.AsNoTracking()
            .Where(r => r.Status == LoyaltyRewardStatus.Available && r.ExpiresOn <= utcToday)
            .Select(r => r.BrandId)
            .Distinct()
            .ToListAsync(ct);

        foreach (var brandId in brandIds)
        {
            await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
            var today = now.InZone(await BranchCalendar.ZoneAsync(tenants, brandId, null, ct)).Date;
            var due = await db.LoyaltyRewards
                .Where(r => r.BrandId == brandId && r.Status == LoyaltyRewardStatus.Available && r.ExpiresOn < today)
                .ToListAsync(ct);
            var expired = due.Count(r => r.ExpireIfPast(today));
            await db.SaveChangesAsync(ct);
            if (expired > 0)
            {
                LogExpired(logger, brandId, expired);
            }
        }

        await session.SetTenantAsync(TenantScope.Platform, ct);
    }

    [LoggerMessage(Level = LogLevel.Information, Message = "Expired {Count} loyalty rewards for brand {BrandId}")]
    private static partial void LogExpired(ILogger logger, Guid brandId, int count);
}

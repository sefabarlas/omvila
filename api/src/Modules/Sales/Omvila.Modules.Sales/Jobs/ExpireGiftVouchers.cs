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
/// ExpireGiftVouchers (sureler-ve-ayarlar.md § Hediye çeki; dilim-09 kabul kriteri 8): son günü geçen Active çek Expired olur. Son gün
/// satış şubesinin yerel takvimine göredir (bu gün dahil). Adaylar platform kapsamında UTC gününe göre geniş bulunur, her marka kendi
/// kiracı bağlamında şube saatiyle kesinleştirilir. Kalan bakiye çekte görünür kalır; bildirim üretilmez.
/// </summary>
internal sealed partial class ExpireGiftVouchers(
    SalesDbContext db,
    IDbSession session,
    ITenantQueries tenants,
    IClock clock,
    ILogger<ExpireGiftVouchers> logger) : IPeriodicJob
{
    public string Key => "ExpireGiftVouchers";

    public async Task RunAsync(CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var utcToday = now.InUtc().Date;
        var brandIds = await db.GiftVouchers.AsNoTracking()
            .Where(v => v.Status == GiftVoucherStatus.Active && v.ExpiresOn <= utcToday)
            .Select(v => v.BrandId)
            .Distinct()
            .ToListAsync(ct);

        foreach (var brandId in brandIds)
        {
            await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
            var expired = await ExpireBrandAsync(brandId, utcToday, now, ct);
            if (expired > 0)
            {
                LogExpired(logger, brandId, expired);
            }
        }

        await session.SetTenantAsync(TenantScope.Platform, ct);
    }

    // Kural: dilim-09 kabul kriteri 8
    private async Task<int> ExpireBrandAsync(Guid brandId, LocalDate utcToday, Instant now, CancellationToken ct)
    {
        var due = await db.GiftVouchers
            .Where(v => v.BrandId == brandId && v.Status == GiftVoucherStatus.Active && v.ExpiresOn <= utcToday)
            .ToListAsync(ct);
        var todayByBranch = new Dictionary<Guid, LocalDate>();
        var expired = 0;
        foreach (var voucher in due)
        {
            if (!todayByBranch.TryGetValue(voucher.BranchId, out var today))
            {
                today = now.InZone(await BranchCalendar.ZoneAsync(tenants, brandId, voucher.BranchId, ct)).Date;
                todayByBranch[voucher.BranchId] = today;
            }

            if (voucher.ExpireIfPast(today))
            {
                expired++;
            }
        }

        await db.SaveChangesAsync(ct);
        return expired;
    }

    [LoggerMessage(Level = LogLevel.Information, Message = "Expired {Count} gift vouchers for brand {BrandId}")]
    private static partial void LogExpired(ILogger logger, Guid brandId, int count);
}

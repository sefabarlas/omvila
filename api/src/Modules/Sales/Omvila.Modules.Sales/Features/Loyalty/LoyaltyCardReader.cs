using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Catalog.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Sales.Features.Loyalty;

/// <summary>
/// Müşterinin sadakat kartı: sayaç (Σ delta), kural özeti ve kullanılabilir haklar (eskiden yeniye). Kural kapalıysa veya hediye
/// hizmeti yoksa program null ve haklar boş döner; damga ve haklar silinmez (dilim-08 § Varsayımlar 3). "Bugün" markanın saat dilimindedir.
/// </summary>
internal sealed class LoyaltyCardReader(SalesDbContext db, IServiceDirectory services, ITenantQueries tenants, IClock clock)
{
    // Kural: sözleşme manageGetCustomerLoyaltyCard; dilim-08 kabul kriteri 9
    public async Task<CustomerLoyaltyCardView> ReadAsync(Guid brandId, Guid brandCustomerId, CancellationToken ct)
    {
        var program = await db.LoyaltyPrograms.AsNoTracking().SingleOrDefaultAsync(p => p.BrandId == brandId, ct);
        var balance = await LoyaltyLedger.BalanceAsync(db, brandId, brandCustomerId, ct);
        if (program is not { IsEnabled: true, RewardServiceId: { } rewardServiceId })
        {
            return new CustomerLoyaltyCardView(null, balance, null, []);
        }

        var today = clock.GetCurrentInstant().InZone(await BranchCalendar.ZoneAsync(tenants, brandId, null, ct)).Date;
        var rewards = await db.LoyaltyRewards.AsNoTracking()
            .Where(r => r.BrandId == brandId && r.BrandCustomerId == brandCustomerId && r.Status == LoyaltyRewardStatus.Available
                && (r.ExpiresOn == null || r.ExpiresOn >= today))
            .OrderBy(r => r.EarnedUtc).ThenBy(r => r.Id)
            .ToListAsync(ct);
        var names = await services.GetSummariesAsync(brandId, rewards.Select(r => r.ServiceId).Append(rewardServiceId).Distinct().ToList(), ct);
        string NameOf(Guid id) => names.GetValueOrDefault(id)?.Name ?? string.Empty;
        return new CustomerLoyaltyCardView(
            new LoyaltyCardProgramView(program.StampTarget, NameOf(rewardServiceId)),
            balance,
            Math.Max(1, program.StampTarget - balance),
            [.. rewards.Select(r => new CustomerLoyaltyRewardView(r.Id, r.ServiceId, NameOf(r.ServiceId), r.EarnedUtc, r.ExpiresOn))]);
    }
}

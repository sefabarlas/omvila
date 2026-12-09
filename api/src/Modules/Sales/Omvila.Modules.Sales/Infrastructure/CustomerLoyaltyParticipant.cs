using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary>
/// Müşteri birleştirme ve KVKK silmesinde sadakat kartının payı (dilim-08 kabul kriteri 11): birleştirmede damga defteri ve haklar
/// hedef karta taşınır, toplam sayaç hedefe ulaşırsa hak aynı işlemde doğar. Silmede defter ve haklar silinir (kişiye bağlı
/// ilerleme; tahsilat kaydı değildir).
/// </summary>
internal sealed class CustomerLoyaltyParticipant(SalesDbContext db, ITenantQueries tenants, IIdGenerator ids, IClock clock)
    : ICustomerMergeParticipant, ICustomerErasureParticipant
{
    // Kural: dilim-08 kabul kriteri 11 (5 + 7 damga, hedef 10 → 1 hak ve sayaç 2)
    public async Task MergeAsync(CustomerMerge merge, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(merge);
        foreach (var card in new[] { merge.SourceBrandCustomerId, merge.TargetBrandCustomerId }.Order())
        {
            await LoyaltyLedger.LockCardAsync(db, card, ct);
        }

        await db.LoyaltyStampEntries
            .Where(e => e.BrandId == merge.BrandId && e.BrandCustomerId == merge.SourceBrandCustomerId)
            .ExecuteUpdateAsync(s => s.SetProperty(e => e.BrandCustomerId, merge.TargetBrandCustomerId), ct);
        await db.LoyaltyRewards
            .Where(r => r.BrandId == merge.BrandId && r.BrandCustomerId == merge.SourceBrandCustomerId)
            .ExecuteUpdateAsync(s => s.SetProperty(r => r.BrandCustomerId, merge.TargetBrandCustomerId), ct);

        var program = await db.LoyaltyPrograms.AsNoTracking().SingleOrDefaultAsync(p => p.BrandId == merge.BrandId, ct);
        if (program is not { IsEnabled: true })
        {
            return;
        }

        var now = clock.GetCurrentInstant();
        var today = now.InZone(await BranchCalendar.ZoneAsync(tenants, merge.BrandId, null, ct)).Date;
        var balance = await LoyaltyLedger.BalanceAsync(db, merge.BrandId, merge.TargetBrandCustomerId, ct);
        if (LoyaltyLedger.Settle(db, ids, program, merge.TargetBrandCustomerId, balance, today, now) > 0)
        {
            await db.SaveChangesAsync(ct);
        }
    }

    public Task<CustomerErasureFootprint> GetFootprintAsync(Guid brandId, Guid brandCustomerId, Instant now, CancellationToken ct) =>
        Task.FromResult(CustomerErasureFootprint.None);

    // Kural: dilim-08 kabul kriteri 11 (KVKK silmesinde defter ve haklar silinir)
    public async Task EraseAsync(CustomerErasure erasure, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(erasure);
        await db.LoyaltyStampEntries
            .Where(e => e.BrandId == erasure.BrandId && e.BrandCustomerId == erasure.BrandCustomerId)
            .ExecuteDeleteAsync(ct);
        await db.LoyaltyRewards
            .Where(r => r.BrandId == erasure.BrandId && r.BrandCustomerId == erasure.BrandCustomerId)
            .ExecuteDeleteAsync(ct);
    }
}

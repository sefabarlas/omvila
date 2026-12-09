using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary><see cref="ILoyaltyCards"/>: tamamlamada hediye kullanımı ve damga (istek transaction'ında).</summary>
internal sealed class LoyaltyCards(SalesDbContext db, IIdGenerator ids, IClock clock) : ILoyaltyCards
{
    // Kural: dilim-08 kabul kriteri 5, 6
    public async Task<Result> RedeemAsync(LoyaltyRewardRedemption redemption, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(redemption);
        var unavailable = Error.Conflict(
            ErrorCodes.LoyaltyRewardUnavailable,
            new Dictionary<string, object?>(StringComparer.Ordinal) { [ILoyaltyCards.LoyaltyRewardMeta] = redemption.LoyaltyRewardId });
        var enabled = await db.LoyaltyPrograms.AnyAsync(p => p.BrandId == redemption.BrandId && p.IsEnabled, ct);
        if (!enabled)
        {
            return unavailable;
        }

        await LoyaltyLedger.LockCardAsync(db, redemption.BrandCustomerId, ct);
        var reward = await db.LoyaltyRewards.SingleOrDefaultAsync(
            r => r.Id == redemption.LoyaltyRewardId && r.BrandId == redemption.BrandId && r.BrandCustomerId == redemption.BrandCustomerId, ct);
        if (reward is null)
        {
            return unavailable;
        }

        var redeemed = reward.Redeem(redemption.AppointmentItemId, redemption.ServiceId, redemption.Today, redemption.UserId, clock.GetCurrentInstant());
        if (!redeemed.IsSuccess)
        {
            return redeemed;
        }

        await db.SaveChangesAsync(ct);
        return Result.Success();
    }

    // Kural: dilim-08 kabul kriteri 2, 3, 4, 7
    public async Task AwardForCompletionAsync(LoyaltyCompletion completion, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(completion);
        var program = await db.LoyaltyPrograms.AsNoTracking().SingleOrDefaultAsync(p => p.BrandId == completion.BrandId, ct);
        if (program is null || !program.GivesStamp(completion.NonRewardServiceIds))
        {
            return;
        }

        await LoyaltyLedger.LockCardAsync(db, completion.BrandCustomerId, ct);
        var now = clock.GetCurrentInstant();
        db.LoyaltyStampEntries.Add(LoyaltyStampEntry.Earn(ids, completion.BrandId, completion.BrandCustomerId, completion.AppointmentId, now));
        await db.SaveChangesAsync(ct);
        var balance = await LoyaltyLedger.BalanceAsync(db, completion.BrandId, completion.BrandCustomerId, ct);
        if (LoyaltyLedger.Settle(db, ids, program, completion.BrandCustomerId, balance, completion.Today, now) > 0)
        {
            await db.SaveChangesAsync(ct);
        }
    }
}

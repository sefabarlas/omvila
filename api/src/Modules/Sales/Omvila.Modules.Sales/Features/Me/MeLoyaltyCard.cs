using Omvila.Modules.Sales.Contracts;

namespace Omvila.Modules.Sales.Features.Me;

/// <summary>Sözleşme MeLoyaltyCard: Paketlerim "Sadakat kartı" kartı (LoyaltyCardProgress + marka; C6).</summary>
internal sealed record MeLoyaltyCard(
    int StampCount,
    int StampTarget,
    int RemainingToReward,
    string RewardServiceName,
    IReadOnlyList<LoyaltyRewardSummary> Rewards,
    MeBrandRef Brand)
{
    public static MeLoyaltyCard From(LoyaltyCardProgress progress, MeBrandRef brand)
    {
        ArgumentNullException.ThrowIfNull(progress);
        return new(progress.StampCount, progress.StampTarget, progress.RemainingToReward, progress.RewardServiceName, progress.Rewards, brand);
    }
}

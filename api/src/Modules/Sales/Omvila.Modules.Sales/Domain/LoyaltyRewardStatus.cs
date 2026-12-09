namespace Omvila.Modules.Sales.Domain;

/// <summary>Sadakat hediye hakkının durumu (alan-modeli.md § LoyaltyReward).</summary>
internal enum LoyaltyRewardStatus
{
    Available,
    Redeemed,
    Expired,
}

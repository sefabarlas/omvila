using System.Text.Json.Serialization;

namespace Omvila.Modules.Sales.Features.Loyalty;

/// <summary>Sözleşme CustomerLoyaltyCard (MusteriKarti "Sadakat kartı 7/10", OdemeAlHediye).</summary>
internal sealed record CustomerLoyaltyCardView(
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] LoyaltyCardProgramView? Program,
    int StampCount,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] int? RemainingToReward,
    IReadOnlyList<CustomerLoyaltyRewardView> Rewards);

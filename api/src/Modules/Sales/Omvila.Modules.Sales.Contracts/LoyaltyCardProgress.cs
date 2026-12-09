namespace Omvila.Modules.Sales.Contracts;

/// <summary>
/// Sözleşme LoyaltyCardProgress: müşteriye gösterilen sadakat kartı ilerlemesi (rezervasyon sayfası Randevum, müşteri uygulaması
/// Paketlerim; C6). Yalnız kural açıkken üretilir.
/// </summary>
public sealed record LoyaltyCardProgress(
    int StampCount,
    int StampTarget,
    int RemainingToReward,
    string RewardServiceName,
    IReadOnlyList<LoyaltyRewardSummary> Rewards);

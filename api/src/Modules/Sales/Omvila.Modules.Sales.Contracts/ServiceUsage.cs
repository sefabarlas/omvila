namespace Omvila.Modules.Sales.Contracts;

/// <summary>Bir hizmetin paketlerdeki ve sadakat kartındaki kullanımı (<see cref="IServiceUsageQueries"/>).</summary>
/// <param name="PackageNames">Hizmeti içeren satıştaki paketlerin adları.</param>
/// <param name="RemainingSessions">Müşterilerin kullanılabilir paketlerinde bu hizmetten kalan seans toplamı.</param>
/// <param name="CustomerCount">Bu hizmetten kalan seansı olan müşteri sayısı.</param>
/// <param name="IsLoyaltyReward">Açık sadakat kartının hediyesi bu hizmet mi.</param>
/// <param name="UnusedRewardCount">Açık sadakat kartında bu hizmete bağlı, kullanılmamış ve süresi geçmemiş hediye hakları.</param>
public sealed record ServiceUsage(
    IReadOnlyList<string> PackageNames, int RemainingSessions, int CustomerCount, bool IsLoyaltyReward, int UnusedRewardCount)
{
    /// <summary>Kullanımdaki hizmet pasifleştirilemez.</summary>
    public bool IsInUse => PackageNames.Count > 0 || RemainingSessions > 0 || IsLoyaltyReward || UnusedRewardCount > 0;
}

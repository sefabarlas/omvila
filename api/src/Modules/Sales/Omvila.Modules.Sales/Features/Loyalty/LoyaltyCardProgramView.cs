namespace Omvila.Modules.Sales.Features.Loyalty;

/// <summary>Müşteri kartı sadakat bloğundaki kural özeti (hedef ve hediye hizmetin adı).</summary>
internal sealed record LoyaltyCardProgramView(int StampTarget, string RewardServiceName);

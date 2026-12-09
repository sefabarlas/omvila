namespace Omvila.Modules.Scheduling.Features.Completion;

/// <summary>Sözleşme LoyaltyRewardRedemptionRequest ("Sadakat hediyesini kullan"; C6).</summary>
/// <param name="AppointmentItemId">Hediye olacak kalem.</param>
/// <param name="LoyaltyRewardId">Kullanılacak hak.</param>
internal sealed record LoyaltyRewardRedemptionRequest(Guid? AppointmentItemId, Guid? LoyaltyRewardId);

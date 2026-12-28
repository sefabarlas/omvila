namespace Omvila.Modules.Platform.Features.ManageSubscription;

/// <summary>Plan seçiminin sonucu: denetim kaydına yazılacak önce/sonra değerleri.</summary>
internal sealed record PlanSelected(Guid SubscriptionId, IReadOnlyDictionary<string, object?> Changes);

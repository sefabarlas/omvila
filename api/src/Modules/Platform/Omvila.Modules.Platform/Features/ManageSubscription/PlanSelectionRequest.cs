namespace Omvila.Modules.Platform.Features.ManageSubscription;

/// <summary>Sözleşme SubscriptionPlanSelection.</summary>
internal sealed record PlanSelectionRequest(string? PlanCode, string? BillingCycle);

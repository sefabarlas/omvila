namespace Omvila.Modules.Platform.Features.LaunchNotifications;

/// <summary>Sözleşme PublicLaunchNotificationCreate.</summary>
internal sealed record LaunchNotificationCreateBody(string? Email, bool? Consent, string? ConsentVersion);

using NodaTime;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>Aynı neden ve kanaldaki iletilemeyen mesajlar.</summary>
/// <param name="Reason">InsufficientCredits, InvalidNumber, Undelivered, ProviderError, Other.</param>
/// <param name="Channel">Sms, WhatsApp, Push, Email.</param>
/// <param name="Count">Mesaj sayısı.</param>
/// <param name="LastOccurredUtc">Son denemenin anı.</param>
public sealed record PlatformUndeliveredGroup(string Reason, string Channel, int Count, Instant LastOccurredUtc);

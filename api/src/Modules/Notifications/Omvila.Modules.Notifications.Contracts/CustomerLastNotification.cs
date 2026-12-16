using NodaTime;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>Sözleşme CustomerLastNotification ("Son bildirim · WhatsApp · teslim edildi").</summary>
/// <param name="Channel">Bildirimin gittiği kanal (WhatsApp, Sms, Push).</param>
/// <param name="Status">Delivered = teslim bilgisi geldi, Sent = gönderildi.</param>
/// <param name="SentUtc">Gönderim anı.</param>
public sealed record CustomerLastNotification(string Channel, string Status, Instant SentUtc);

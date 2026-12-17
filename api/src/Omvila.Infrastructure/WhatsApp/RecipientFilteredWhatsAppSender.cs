using NodaTime;

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// WhatsApp denemesi (T-177): izin listesindeki numaralar sağlayıcıya gider; diğerleri için kanal kapalıdır
/// (<see cref="WhatsAppSendStatus.Disabled"/>), gönderim işi mesajı aynı çalışmada SMS'e geçirir.
/// </summary>
internal sealed class RecipientFilteredWhatsAppSender(IWhatsAppSender inner, IReadOnlySet<string> allowed) : IWhatsAppSender
{
    public Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(message);
        return allowed.Contains(message.PhoneE164)
            ? inner.SendAsync(message, ct)
            : Task.FromResult(new WhatsAppSendResult(WhatsAppSendStatus.Disabled));
    }

    public Task<IReadOnlyDictionary<string, WhatsAppDelivery>> GetDeliveriesAsync(
        IReadOnlyCollection<string> messageIds, Instant since, CancellationToken ct) => inner.GetDeliveriesAsync(messageIds, since, ct);
}

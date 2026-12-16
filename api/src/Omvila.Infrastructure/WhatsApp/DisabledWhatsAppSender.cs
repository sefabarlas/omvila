using NodaTime;

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>Sağlayıcı seçilmemiş: hiçbir mesaj gitmez, plan sıradaki kanala geçer.</summary>
internal sealed class DisabledWhatsAppSender : IWhatsAppSender
{
    public Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct) =>
        Task.FromResult(new WhatsAppSendResult(WhatsAppSendStatus.Disabled));

    public Task<IReadOnlyDictionary<string, WhatsAppDelivery>> GetDeliveriesAsync(
        IReadOnlyCollection<string> messageIds, Instant since, CancellationToken ct) =>
        Task.FromResult<IReadOnlyDictionary<string, WhatsAppDelivery>>(new Dictionary<string, WhatsAppDelivery>(StringComparer.Ordinal));
}

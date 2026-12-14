namespace Omvila.Infrastructure.WhatsApp;

/// <summary>Sağlayıcı seçilmemiş: hiçbir mesaj gitmez, plan sıradaki kanala geçer.</summary>
internal sealed class DisabledWhatsAppSender : IWhatsAppSender
{
    public Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct) =>
        Task.FromResult(new WhatsAppSendResult(WhatsAppSendStatus.Disabled));
}

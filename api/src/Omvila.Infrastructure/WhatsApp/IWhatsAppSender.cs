namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// WhatsApp sağlayıcısı (T-176, T-177; AGENTS.md: dış servisler arayüz arkasında). Doğrudan çağrılmaz: bildirimler
/// notification_outbox'a yazılır, DispatchNotifications işi bu arayüzle gönderir (bildirimler.md § WhatsApp).
/// </summary>
public interface IWhatsAppSender
{
    Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct);
}

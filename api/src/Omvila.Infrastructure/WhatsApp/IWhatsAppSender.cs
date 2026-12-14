using NodaTime;

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// WhatsApp sağlayıcısı (T-176, T-177; AGENTS.md: dış servisler arayüz arkasında). Doğrudan çağrılmaz: bildirimler
/// notification_outbox'a yazılır, DispatchNotifications işi bu arayüzle gönderir (bildirimler.md § WhatsApp).
/// </summary>
public interface IWhatsAppSender
{
    Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct);

    /// <summary>
    /// Mesajların teslim durumu, sağlayıcı kimliğine göre. Bilinmeyen veya o an sorgulanamayan mesaj sözlükte yoktur;
    /// çağıran sonra yeniden sorar.
    /// </summary>
    /// <param name="messageIds">Sorgulanan sağlayıcı kimlikleri.</param>
    /// <param name="since">En eski mesajın gönderim anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<string, WhatsAppDelivery>> GetDeliveriesAsync(
        IReadOnlyCollection<string> messageIds, Instant since, CancellationToken ct);
}

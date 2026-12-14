using NodaTime;
using Omvila.Infrastructure.Observability;

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// Seçili sağlayıcının önünde gönderim sonucunu sayar (ADR-0012). Mesaj içeriği ve numara metriğe girmez; yalnız sonuç
/// (accepted, rejected, error). Kapalı kanal sayılmaz.
/// </summary>
internal sealed class MeteredWhatsAppSender(IWhatsAppSender inner) : IWhatsAppSender
{
    public async Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct)
    {
        WhatsAppSendResult result;
        try
        {
            result = await inner.SendAsync(message, ct);
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            OmvilaMetrics.WhatsAppSent("error");
            throw;
        }

        if (result.Status != WhatsAppSendStatus.Disabled)
        {
            OmvilaMetrics.WhatsAppSent(result.Status == WhatsAppSendStatus.Accepted ? "accepted" : "rejected");
        }

        return result;
    }

    public Task<IReadOnlyDictionary<string, WhatsAppDelivery>> GetDeliveriesAsync(
        IReadOnlyCollection<string> messageIds, Instant since, CancellationToken ct) => inner.GetDeliveriesAsync(messageIds, since, ct);
}

using Omvila.Infrastructure.Observability;

namespace Omvila.Infrastructure.Sms;

/// <summary>
/// Seçili sağlayıcının önünde gönderim sonucunu sayar (ADR-0012; uyarı: sağlayıcı reddi). Mesaj içeriği ve numara
/// metriğe girmez; yalnız sonuç (accepted, rejected, error).
/// </summary>
internal sealed class MeteredSmsSender(ISmsSender inner) : ISmsSender
{
    public async Task<SmsSendResult> SendAsync(SmsMessage message, CancellationToken ct)
    {
        SmsSendResult result;
        try
        {
            result = await inner.SendAsync(message, ct);
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            OmvilaMetrics.SmsSent("error");
            throw;
        }

        OmvilaMetrics.SmsSent(result.Succeeded ? "accepted" : "rejected");
        return result;
    }
}

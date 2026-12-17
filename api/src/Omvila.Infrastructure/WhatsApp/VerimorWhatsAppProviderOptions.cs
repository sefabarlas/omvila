namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// appsettings "WhatsApp:Providers:verimor" (T-176). Anahtar depoya girmez; ortamdan gelir:
/// <c>WhatsApp__Providers__verimor__ApiKey</c> (OİM → WhatsApp → API anahtarları; test ve canlı ayrı anahtar).
/// </summary>
public sealed class VerimorWhatsAppProviderOptions
{
    public const string Section = "WhatsApp:Providers:verimor";

    public string ApiKey { get; set; } = string.Empty;

    /// <summary>
    /// Dakikada en çok istek (gönderim ve teslim sorgusu birlikte; sureler-ve-ayarlar.md). Verimor'un sınırı IP başına 60'tır;
    /// payı saat kayması ve elle yapılan istekler içindir. Verimor sınırı yükseltirse yalnız bu değer değişir.
    /// </summary>
    public int MaxRequestsPerMinute { get; set; } = 55;

    internal bool IsValid() => !string.IsNullOrWhiteSpace(ApiKey) && MaxRequestsPerMinute > 0;
}

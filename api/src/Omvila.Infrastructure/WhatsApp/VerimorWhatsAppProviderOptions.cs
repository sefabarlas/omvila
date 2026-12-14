namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// appsettings "WhatsApp:Providers:verimor" (T-176). Anahtar depoya girmez; ortamdan gelir:
/// <c>WhatsApp__Providers__verimor__ApiKey</c> (OİM → WhatsApp → API anahtarları; test ve canlı ayrı anahtar).
/// </summary>
public sealed class VerimorWhatsAppProviderOptions
{
    public const string Section = "WhatsApp:Providers:verimor";

    public string ApiKey { get; set; } = string.Empty;

    internal bool IsValid() => !string.IsNullOrWhiteSpace(ApiKey);
}

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// appsettings "WhatsApp" bölümü. Sağlayıcı: boş → kapalı, "Fake" (geliştirme, test, izinli Staging) veya "Verimor" (T-176).
/// </summary>
public sealed class WhatsAppOptions
{
    public const string Section = "WhatsApp";

    public const string FakeProvider = "Fake";

    public const string VerimorProvider = "Verimor";

    public string Provider { get; set; } = string.Empty;

    /// <summary>Kanal açık mı (sağlayıcı seçili)?</summary>
    public bool IsEnabled => Provider.Length > 0;

    internal bool IsValid() => Provider is "" or FakeProvider or VerimorProvider;
}

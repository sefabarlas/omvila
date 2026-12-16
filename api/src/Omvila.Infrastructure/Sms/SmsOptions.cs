namespace Omvila.Infrastructure.Sms;

/// <summary>appsettings "Sms" bölümü. Sağlayıcı: boş → SMS kapalı (T-177), "Fake" (geliştirme, test, izinli Staging), "Mutlucell" (T-03, OMVILA başlığı onaylı) veya "Verimor".</summary>
public sealed class SmsOptions
{
    public const string Section = "Sms";

    public const string FakeProvider = "Fake";

    public const string VerimorProvider = "Verimor";

    public const string MutlucellProvider = "Mutlucell";

    public string Provider { get; set; } = string.Empty;

    /// <summary>SMS açık mı? Kapalıyken kanal planındaki SMS adımı atlanır; yalnız SMS'i olan mesaj gönderilmez.</summary>
    public bool IsEnabled => Provider.Length > 0;

    /// <summary>Gönderen başlığı varsayılanı ve giriş kodlarının gönderen adı (bildirimler.md: "OMVILA").</summary>
    public string DefaultSender { get; set; } = string.Empty;
}

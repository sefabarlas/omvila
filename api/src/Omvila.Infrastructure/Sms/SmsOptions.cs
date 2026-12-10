namespace Omvila.Infrastructure.Sms;

/// <summary>appsettings "Sms" bölümü. Sağlayıcı: "Fake" (geliştirme, test, izinli Staging) veya "Verimor" (T-03).</summary>
public sealed class SmsOptions
{
    public const string Section = "Sms";

    public const string FakeProvider = "Fake";

    public const string VerimorProvider = "Verimor";

    public string Provider { get; set; } = string.Empty;

    /// <summary>Gönderen başlığı varsayılanı ve giriş kodlarının gönderen adı (bildirimler.md: "OMVILA").</summary>
    public string DefaultSender { get; set; } = string.Empty;
}

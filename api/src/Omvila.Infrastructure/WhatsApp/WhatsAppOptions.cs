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

    /// <summary>
    /// Deneme (T-177): virgülle ayrılmış E.164 numaralar. Doluysa WhatsApp yalnız bu numaralara gider; diğer numaralar için
    /// kanal kapalı sayılır ve mesaj aynı çalışmada SMS'e geçer. Ekran metinleri bu sürede SMS'i anlatır (MessageChannels).
    /// Boş: kısıt yok. Ortamdan: <c>WhatsApp__AllowedRecipients</c>.
    /// </summary>
    public string AllowedRecipients { get; set; } = string.Empty;

    /// <summary>İzin listesi dolu mu?</summary>
    public bool RestrictsRecipients => ParseRecipients(AllowedRecipients).Count > 0;

    public static IReadOnlySet<string> ParseRecipients(string? value) =>
        (value ?? string.Empty).Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .ToHashSet(StringComparer.Ordinal);

    /// <summary>Kanal açık mı (sağlayıcı seçili)?</summary>
    public bool IsEnabled => Provider.Length > 0;

    internal bool IsValid() => Provider is "" or FakeProvider or VerimorProvider;
}

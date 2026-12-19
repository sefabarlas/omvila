using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform;

/// <summary>
/// "Platform:AppVersions" (sureler-ve-ayarlar.md § Mobil sürüm denetimi; T-182). Kural hiç düzenlenmemişse en düşük ve önerilen sürüm buradan
/// okunur; mağaza adresi her zaman buradandır. Kodda sürüm yazılmaz.
/// </summary>
public sealed class AppVersionOptions
{
    /// <summary>DeviceWindowDays: "Önerilenin altında" ve etki sayımında son kaç günde görülen cihaz sayılır.</summary>
    public int DeviceWindowDays { get; set; }

    /// <summary>CacheSeconds: 426 denetiminin kuralları bellekte tuttuğu süre (saniye; 0 = her istekte oku).</summary>
    public int CacheSeconds { get; set; }

    /// <summary>Uygulama başına (Customer, Business) platform başına (iOS, Android) varsayılan.</summary>
    public IDictionary<string, IDictionary<string, AppVersionDefaults>> Apps { get; } = new Dictionary<string, IDictionary<string, AppVersionDefaults>>(StringComparer.Ordinal);

    internal AppVersionDefaults For(MobileApp app, MobilePlatform platform) => Apps[app.ToString()][platform.ToString()];

    internal bool IsValid() =>
        DeviceWindowDays > 0 && CacheSeconds >= 0
        && Enum.GetValues<MobileApp>().All(app => Apps.TryGetValue(app.ToString(), out var platforms)
            && Enum.GetValues<MobilePlatform>().All(p => platforms.TryGetValue(p.ToString(), out var d) && d.IsValid()));
}

using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform;

/// <summary>Bir uygulama ve platformun varsayılan sürümleri ve mağaza adresi.</summary>
public sealed class AppVersionDefaults
{
    public string MinimumVersion { get; set; } = string.Empty;

    public string RecommendedVersion { get; set; } = string.Empty;

    /// <summary>Mağaza sayfası (https).</summary>
    public string StoreUrl { get; set; } = string.Empty;

    internal AppVersion Minimum => AppVersion.TryParse(MinimumVersion, out var v) ? v : default;

    internal AppVersion Recommended => AppVersion.TryParse(RecommendedVersion, out var v) ? v : default;

    internal bool IsValid() =>
        AppVersion.TryParse(MinimumVersion, out var min) && AppVersion.TryParse(RecommendedVersion, out var rec) && rec >= min
        && Uri.TryCreate(StoreUrl, UriKind.Absolute, out var url) && string.Equals(url.Scheme, Uri.UriSchemeHttps, StringComparison.Ordinal);
}

namespace Omvila.Infrastructure.Files;

/// <summary>appsettings "FileStorage".</summary>
public sealed class FileStorageOptions
{
    public const string Section = "FileStorage";

    /// <summary>Kök klasör (göreli ise uygulama çalışma dizinine göre).</summary>
    public string RootPath { get; set; } = string.Empty;

    /// <summary>
    /// Herkese açık dosya adreslerinin kökü (marka logosu T-158 (3), personel fotoğrafı T-159): API'nin dışarıdan görünen adresi.
    /// Yalnız logo veya fotoğraf yüklenirken gerekir; canlıda ayrı alan adı barındırma kararıyla (T-07).
    /// </summary>
    public Uri? PublicBaseUrl { get; set; }

    internal bool IsValid() => !string.IsNullOrWhiteSpace(RootPath) && PublicBaseUrl is null or { IsAbsoluteUri: true };
}

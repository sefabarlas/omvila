namespace Omvila.Infrastructure.Files;

/// <summary>appsettings "FileStorage".</summary>
public sealed class FileStorageOptions
{
    public const string Section = "FileStorage";

    /// <summary>Yerel disk (<see cref="DiskFileStorage"/>); varsayılan.</summary>
    public const string DiskProvider = "Disk";

    /// <summary>S3 uyumlu nesne deposu (<see cref="S3FileStorage"/>; canlı ortam, ADR-0011).</summary>
    public const string S3Provider = "S3";

    /// <summary>Depo türü: <see cref="DiskProvider"/> veya <see cref="S3Provider"/>.</summary>
    public string Provider { get; set; } = DiskProvider;

    /// <summary>Kök klasör (göreli ise uygulama çalışma dizinine göre). Yalnız Disk deposunda gerekir.</summary>
    public string RootPath { get; set; } = string.Empty;

    /// <summary>S3 deposu ayarları; yalnız <see cref="Provider"/> = S3 iken okunur.</summary>
    public S3StorageOptions S3 { get; set; } = new();

    /// <summary>
    /// Herkese açık dosya adreslerinin kökü (marka logosu T-159 (3), personel fotoğrafı T-160): API'nin dışarıdan görünen adresi.
    /// Yalnız logo veya fotoğraf yüklenirken gerekir. S3 deposunda da dosyalar API'den sunulur; kova herkese açık değildir.
    /// </summary>
    public Uri? PublicBaseUrl { get; set; }

    internal bool IsValid() => Provider switch
    {
        DiskProvider => !string.IsNullOrWhiteSpace(RootPath),
        S3Provider => S3.IsValid(),
        _ => false,
    } && PublicBaseUrl is null or { IsAbsoluteUri: true };
}

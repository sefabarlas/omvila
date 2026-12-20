using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Domain;

/// <summary>
/// Uygulama ve platform başına sürüm kuralı (sözlük AppVersionPolicy; T-183). Platform verisidir. Satır ilk düzenlemede açılır; o zamana kadar
/// değerler yapılandırmadaki varsayılandır (Platform:AppVersions). Bundan eski sürüm açılmaz (426 app_update_required); önerilenden eski sürümde
/// "Yeni sürüm hazır" şeridi gösterilir. Mağaza adresi yapılandırmadandır, burada saklanmaz.
/// </summary>
internal sealed class AppVersionPolicy
{
    private AppVersionPolicy()
    {
    }

    public Guid Id { get; private set; }

    public MobileApp App { get; private set; }

    public MobilePlatform Platform { get; private set; }

    public string MinimumVersion { get; private set; } = string.Empty;

    public string RecommendedVersion { get; private set; } = string.Empty;

    public Guid? UpdatedByUserId { get; private set; }

    public Instant? UpdatedUtc { get; private set; }

    /// <summary>Satır sürümü (xmin; If-Match). Satır yokken W/"0".</summary>
    public uint Version { get; private set; }

    public static AppVersionPolicy Create(Guid id, MobileApp app, MobilePlatform platform, AppVersion minimum, AppVersion recommended)
    {
        Ensure(minimum, recommended);
        return new AppVersionPolicy
        {
            Id = id,
            App = app,
            Platform = platform,
            MinimumVersion = minimum.ToString(),
            RecommendedVersion = recommended.ToString(),
        };
    }

    /// <summary>
    /// "Sürüm kuralını düzenle" doğrulaması (adminUpdateAppVersionPolicy): biçim, önerilen ≥ en düşük, en düşük yükselirken mağaza onayı.
    /// </summary>
    /// <param name="minimum">Girilen en düşük sürüm.</param>
    /// <param name="recommended">Girilen önerilen sürüm.</param>
    /// <param name="storeAvailabilityConfirmed">"… mağazada herkese açık" onayı.</param>
    /// <param name="currentMinimum">Şu an geçerli en düşük sürüm (satır veya varsayılan).</param>
    public static Result<(AppVersion Minimum, AppVersion Recommended)> Check(
        string? minimum, string? recommended, bool? storeAvailabilityConfirmed, AppVersion currentMinimum)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var min = Parse(minimum, "minimumVersion", errors);
        var rec = Parse(recommended, "recommendedVersion", errors);
        if (min is { } m && rec is { } r)
        {
            if (r < m)
            {
                errors["recommendedVersion"] = ["out_of_range"];
            }

            if (m > currentMinimum && storeAvailabilityConfirmed != true)
            {
                errors["storeAvailabilityConfirmed"] = ["required"];
            }
        }

        return errors.Count > 0 ? Error.Validation(errors) : (min!.Value, rec!.Value);
    }

    /// <summary>Yüklü sürüm en düşük sürümden eskiyse uygulama kullanılamaz.</summary>
    public static bool Blocks(AppVersion minimum, AppVersion installed) => installed < minimum;

    /// <summary>İsteğin yüzeyinden uygulama: /manage → Business, /me ve /public → Customer; diğer yüzeyler denetlenmez.</summary>
    public static MobileApp? AppForPath(string path)
    {
        if (Under(path, "/api/v1/manage"))
        {
            return MobileApp.Business;
        }

        return Under(path, "/api/v1/me") || Under(path, "/api/v1/public") ? MobileApp.Customer : null;
    }

    /// <summary>X-App-Platform başlığı (sözleşme DevicePlatform; büyük/küçük harf duyarlı).</summary>
    public static bool TryParsePlatform(string? text, out MobilePlatform platform)
    {
        platform = default;
        switch (text)
        {
            case nameof(MobilePlatform.iOS):
                platform = MobilePlatform.iOS;
                return true;
            case nameof(MobilePlatform.Android):
                platform = MobilePlatform.Android;
                return true;
            default:
                return false;
        }
    }

    public void Change(AppVersion minimum, AppVersion recommended, Guid updatedBy, Instant now)
    {
        Ensure(minimum, recommended);
        MinimumVersion = minimum.ToString();
        RecommendedVersion = recommended.ToString();
        UpdatedByUserId = updatedBy;
        UpdatedUtc = now;
    }

    private static void Ensure(AppVersion minimum, AppVersion recommended)
    {
        if (recommended < minimum)
        {
            throw new DomainException("Önerilen sürüm en düşük sürümden eski olamaz.");
        }
    }

    private static bool Under(string path, string prefix) =>
        path.StartsWith(prefix, StringComparison.OrdinalIgnoreCase)
        && (path.Length == prefix.Length || path[prefix.Length] == '/');

    private static AppVersion? Parse(string? text, string field, Dictionary<string, string[]> errors)
    {
        if (string.IsNullOrEmpty(text))
        {
            errors[field] = ["required"];
            return null;
        }

        if (!AppVersion.TryParse(text, out var version))
        {
            errors[field] = ["invalid_format"];
            return null;
        }

        return version;
    }
}

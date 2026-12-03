using System.Text.RegularExpressions;
using NodaTime;
using NodaTime.Text;

namespace Omvila.Modules.Platform.Domain;

/// <summary>
/// Açılış duyurusu kaydı ("Haber al"; alan-modeli.md § Platform, T-153). Platform verisidir: markaya bağlı değildir. Adres kırpılıp
/// küçük harfe çevrilerek saklanır ve benzersizdir. Onayın ispatı için onay anı, onay metninin sürümü ve istek IP'si saklanır
/// (KVKK, 6563; ürün sahibi kararı 2026-12-03); tarayıcı bilgisi tutulmaz. Adres yalnız açılış duyurusu için kullanılır.
/// </summary>
internal sealed partial class LaunchNotification
{
    public const int EmailMaxLength = 160;

    public const int ConsentVersionLength = 10;

    /// <summary>IPv6 metninin en uzun hâli (IPv4 eşlemeli).</summary>
    public const int ConsentIpMaxLength = 45;

    private LaunchNotification()
    {
    }

    public Guid Id { get; private set; }

    public string Email { get; private set; } = string.Empty;

    /// <summary>Onay kutusunun işaretlendiği an (kayıt anı).</summary>
    public Instant ConsentedUtc { get; private set; }

    /// <summary>Kullanıcının gördüğü onay ve aydınlatma metninin sürümü (yayım tarihi, YYYY-AA-GG); eski istemcide yok.</summary>
    public string? ConsentVersion { get; private set; }

    /// <summary>Onayın verildiği isteğin IP adresi (güvenilen ters vekil arkasında gerçek istemci).</summary>
    public string? ConsentIp { get; private set; }

    public static LaunchNotification Create(Guid id, string normalizedEmail, Instant now, string? consentVersion, string? consentIp) =>
        new() { Id = id, Email = normalizedEmail, ConsentedUtc = now, ConsentVersion = consentVersion, ConsentIp = consentIp };

    /// <summary>Kırpar ve küçük harfe çevirir (kültürden bağımsız).</summary>
    public static string Normalize(string? email) => (email ?? string.Empty).Trim().ToLowerInvariant();

    /// <summary>Normalleştirilmiş adres için hata kodu (required, too_long, invalid_format); geçerliyse null.</summary>
    public static string? ValidateEmail(string normalizedEmail) =>
        normalizedEmail.Length == 0 ? "required"
        : normalizedEmail.Length > EmailMaxLength ? "too_long"
        : EmailPattern().IsMatch(normalizedEmail) ? null
        : "invalid_format";

    /// <summary>Verilmediyse null; verildiyse YYYY-AA-GG biçiminde geçerli bir tarih değilse invalid_format.</summary>
    public static string? ValidateConsentVersion(string? version) =>
        version is null || (version.Length == ConsentVersionLength && LocalDatePattern.Iso.Parse(version).Success) ? null : "invalid_format";

    [GeneratedRegex(@"^[^@\s]+@[^@\s]+\.[^@\s]+$", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex EmailPattern();
}

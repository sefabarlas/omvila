using System.Text.RegularExpressions;
using NodaTime;

namespace Omvila.Modules.Platform.Domain;

/// <summary>
/// Açılış duyurusu kaydı ("Haber al"; alan-modeli.md § Platform, T-153). Platform verisidir: markaya bağlı değildir. Adres kırpılıp
/// küçük harfe çevrilerek saklanır ve benzersizdir; IP ve tarayıcı bilgisi tutulmaz. Adres yalnız açılış duyurusu için kullanılır.
/// </summary>
internal sealed partial class LaunchNotification
{
    public const int EmailMaxLength = 160;

    private LaunchNotification()
    {
    }

    public Guid Id { get; private set; }

    public string Email { get; private set; } = string.Empty;

    /// <summary>Onay kutusunun işaretlendiği an (kayıt anı).</summary>
    public Instant ConsentedUtc { get; private set; }

    public static LaunchNotification Create(Guid id, string normalizedEmail, Instant now) =>
        new() { Id = id, Email = normalizedEmail, ConsentedUtc = now };

    /// <summary>Kırpar ve küçük harfe çevirir (kültürden bağımsız).</summary>
    public static string Normalize(string? email) => (email ?? string.Empty).Trim().ToLowerInvariant();

    /// <summary>Normalleştirilmiş adres için hata kodu (required, too_long, invalid_format); geçerliyse null.</summary>
    public static string? ValidateEmail(string normalizedEmail) =>
        normalizedEmail.Length == 0 ? "required"
        : normalizedEmail.Length > EmailMaxLength ? "too_long"
        : EmailPattern().IsMatch(normalizedEmail) ? null
        : "invalid_format";

    [GeneratedRegex(@"^[^@\s]+@[^@\s]+\.[^@\s]+$", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex EmailPattern();
}

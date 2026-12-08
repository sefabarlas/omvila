using Microsoft.AspNetCore.Http;
using NodaTime;

namespace Omvila.Modules.Identity.Security;

/// <summary>
/// Web panellerin yenileme çerezi (ADR-0007): HttpOnly; Secure; SameSite=Strict; yolu yalnız yüzeyin kimlik uçları.
/// Salon paneli <see cref="Manage"/> (omvila_rt): "Bu bilgisayarda 30 gün hatırla" işaretliyse kalıcı, değilse oturum çerezi.
/// Platform paneli <see cref="Admin"/> (omvila_admin_rt; A3 bulgu 16): her zaman oturum çerezi (tarayıcı kapanınca düşer).
/// </summary>
internal sealed class RefreshTokenCookie
{
    public static readonly RefreshTokenCookie Manage = new("omvila_rt", "/api/v1/manage/auth");
    public static readonly RefreshTokenCookie Admin = new("omvila_admin_rt", "/api/v1/admin/auth");

    private RefreshTokenCookie(string name, string path)
    {
        Name = name;
        Path = path;
    }

    /// <summary>Bilinen bütün yenileme çerezleri (CSRF süzgeci).</summary>
    public static IReadOnlyList<RefreshTokenCookie> All { get; } = [Manage, Admin];

    public string Name { get; }

    public string Path { get; }

    public void Append(HttpResponse response, IssuedRefreshToken token) =>
        response.Cookies.Append(Name, token.Token, Options(token.RememberDevice ? token.ExpiresUtc.ToDateTimeOffset() : null));

    public string? Read(HttpRequest request) =>
        request.Cookies.TryGetValue(Name, out var value) && !string.IsNullOrWhiteSpace(value) ? value : null;

    public void Delete(HttpResponse response) => response.Cookies.Delete(Name, Options(expires: null));

    private CookieOptions Options(DateTimeOffset? expires) => new()
    {
        HttpOnly = true,
        Secure = true,
        SameSite = SameSiteMode.Strict,
        Path = Path,
        Expires = expires,
        IsEssential = true,
    };
}

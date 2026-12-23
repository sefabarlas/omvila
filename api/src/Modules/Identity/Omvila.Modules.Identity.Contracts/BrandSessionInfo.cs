using NodaTime;

namespace Omvila.Modules.Identity.Contracts;

/// <summary>Marka kullanıcısının bir girişi (platform paneli "Etkinlik"; Dilim 12).</summary>
/// <param name="Id">Oturum (jeton ailesi); UUID v7 olduğu için giriş sırasındadır.</param>
/// <param name="FullName">Kullanıcının adı.</param>
/// <param name="Role">Üyelik rolü (<see cref="Roles"/>).</param>
/// <param name="IsMobile">OMVILA İşletme uygulaması mı (değilse salon paneli).</param>
/// <param name="SignedInUtc">Giriş anı.</param>
/// <param name="LastActiveUtc">Son jeton yenileme.</param>
/// <param name="ClosedUtc">Çıkış, yetki değişikliği veya süre dolumu; oturum açıksa null.</param>
public sealed record BrandSessionInfo(
    Guid Id, string FullName, string Role, bool IsMobile, Instant SignedInUtc, Instant LastActiveUtc, Instant? ClosedUtc);

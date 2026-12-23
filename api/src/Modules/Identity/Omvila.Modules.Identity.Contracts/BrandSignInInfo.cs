using NodaTime;

namespace Omvila.Modules.Identity.Contracts;

/// <summary>Markadaki en son giriş (platform paneli "Son giriş").</summary>
/// <param name="SignedInUtc">Giriş anı.</param>
/// <param name="FullName">Giren kullanıcının adı.</param>
public sealed record BrandSignInInfo(Instant SignedInUtc, string FullName);

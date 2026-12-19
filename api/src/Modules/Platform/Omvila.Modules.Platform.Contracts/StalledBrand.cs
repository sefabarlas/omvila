using NodaTime;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>Kurulumu eksik marka.</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="Name">Ad.</param>
/// <param name="SignedUpUtc">Kayıt anı.</param>
/// <param name="MissingServices">Aktif hizmet yok.</param>
/// <param name="MissingWorkingHours">Çalışma saati girilmedi.</param>
public sealed record StalledBrand(Guid BrandId, string Name, Instant SignedUpUtc, bool MissingServices, bool MissingWorkingHours);

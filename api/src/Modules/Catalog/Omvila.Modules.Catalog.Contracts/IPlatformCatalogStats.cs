using NodaTime;

namespace Omvila.Modules.Catalog.Contracts;

/// <summary>
/// Platform paneli aktivasyon hunisi ("Hizmet ekledi") ve marka detayı zaman çizelgesi ("İlk hizmet"). Platform okuma servisidir (ADR-0006): yalnız admin yüzeyinin platform
/// bağlamında çağrılır, başka bağlamda istisna atar.
/// </summary>
public interface IPlatformCatalogStats
{
    /// <summary>Verilen markalardan en az bir etkin hizmeti olanlar.</summary>
    /// <param name="brandIds">Markalar.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlySet<Guid>> GetBrandsWithServicesAsync(IReadOnlyCollection<Guid> brandIds, CancellationToken ct);

    /// <summary>Markanın ilk hizmetinin eklendiği an (sonradan arşivlenmiş olsa da); hiç eklenmediyse null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<Instant?> GetFirstServiceUtcAsync(Guid brandId, CancellationToken ct);
}

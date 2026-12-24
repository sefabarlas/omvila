using NodaTime;

namespace Omvila.Modules.Identity.Contracts;

/// <summary>
/// Markanın kullanıcı oturumları (platform paneli "Etkinlik"; Dilim 12, T-185). Platform okuma servisidir (ADR-0006): yalnız admin
/// yüzeyinin platform bağlamında çağrılır, başka bağlamda istisna atar. Telefon, IP ve jeton bilgisi dönmez.
/// </summary>
public interface IBrandSessionDirectory
{
    /// <summary><paramref name="activeSinceUtc"/>'den beri açılan veya etkin olan salon oturumları, girişe göre yeniden eskiye.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="activeSinceUtc">Pencerenin başı.</param>
    /// <param name="before">Bu oturumdan daha eski girişler (sayfalama); ilk sayfada null.</param>
    /// <param name="limit">En fazla satır.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<BrandSessionInfo>> ListAsync(Guid brandId, Instant activeSinceUtc, Guid? before, int limit, CancellationToken ct);

    /// <summary>
    /// Markaların son salon oturumu etkinliği (giriş veya jeton yenileme; dikkat işareti "Giriş yok"). Kayıtlı oturumu olmayan marka
    /// sözlükte yoktur.
    /// </summary>
    /// <param name="brandIds">Markalar.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, Instant>> GetLastActivityAsync(IReadOnlyCollection<Guid> brandIds, CancellationToken ct);
}

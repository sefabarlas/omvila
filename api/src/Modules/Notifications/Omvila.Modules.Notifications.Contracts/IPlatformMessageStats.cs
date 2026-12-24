using NodaTime;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>
/// Platform paneli mesaj sayıları (marka detayı "İletilemeyen mesajlar"). Platform okuma servisidir (ADR-0006): yalnız admin
/// yüzeyinin platform bağlamında çağrılır, başka bağlamda istisna atar. Telefon ve mesaj metni dönmez.
/// </summary>
public interface IPlatformMessageStats
{
    /// <summary>Markanın verilen andan bu yana denenen ve iletilemeyen mesajları.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="since">Pencere başı.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<PlatformUndeliveredMessages> GetUndeliveredAsync(Guid brandId, Instant since, CancellationToken ct);

    /// <summary>Verilen andan bu yana denenen ve başarısız mesaj, marka başına (dikkat işareti); mesajı olmayan marka sözlükte yoktur.</summary>
    /// <param name="brandIds">Markalar.</param>
    /// <param name="since">Pencere başı.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, PlatformMessageFailures>> CountFailuresAsync(IReadOnlyCollection<Guid> brandIds, Instant since, CancellationToken ct);
}

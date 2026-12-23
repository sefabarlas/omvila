using NodaTime;

namespace Omvila.Modules.Sales.Contracts;

/// <summary>
/// Platform paneli "Kullandığı özellikler" sayıları (marka detayı Kullanım sekmesi). Platform okuma servisidir (ADR-0006): yalnız
/// admin yüzeyinin platform bağlamında çağrılır, başka bağlamda istisna atar. Tutar ve müşteri dönmez.
/// </summary>
public interface IPlatformSalesStats
{
    /// <summary>Markanın verilen andan bu yana satış kayıtlarının sayısı.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="since">Pencere başı.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<PlatformSalesUsage> GetUsageAsync(Guid brandId, Instant since, CancellationToken ct);
}
